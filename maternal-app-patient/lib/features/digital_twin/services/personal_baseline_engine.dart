import 'dart:convert';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/sqflite_web_stub.dart'
    if (dart.library.io) 'package:sqflite/sqflite.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/domain/digital_twin_snapshot.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// Computes a mother's personal rolling 7-day baseline (mean, std-dev, and drift)
/// from locally cached vitals (Sqflite on mobile, SharedPreferences on Web) and
/// Supabase `vitals_logs`, flagging personal drift alerts even below static 140/90 cutoffs.
class PersonalBaselineEngine {
  static final PersonalBaselineEngine instance = PersonalBaselineEngine._();
  PersonalBaselineEngine._();

  Database? _db;
  final Map<String, List<VitalsReading>> _memoryFallback = {};

  Future<Database?> _ensureDb() async {
    if (kIsWeb) return null;
    if (_db != null) return _db;
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'digital_twin_vitals_cache.db');
      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS vitals_7d_cache (
              id TEXT PRIMARY KEY,
              patient_id TEXT NOT NULL,
              recorded_at TEXT NOT NULL,
              payload_json TEXT NOT NULL
            )
          ''');
        },
      );
      return _db;
    } catch (_) {
      return null;
    }
  }

  /// Pure statistical rolling baseline computation over up to 7 days of readings.
  RollingVitalsBaseline computeBaselineFromReadings(
    List<VitalsReading> readings, {
    double? currentSystolic,
    double? currentDiastolic,
    double? currentWeightKg,
  }) {
    final cutoff = DateTime.now().toUtc().subtract(const Duration(days: 7));
    final recent = readings
        .where((r) => r.recordedAt.toUtc().isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    final sysValues = recent
        .map((r) => r.systolicBp)
        .whereType<double>()
        .where((v) => v > 50 && v < 250)
        .toList();
    final diaValues = recent
        .map((r) => r.diastolicBp)
        .whereType<double>()
        .where((v) => v > 30 && v < 180)
        .toList();
    final spo2Values = recent
        .map((r) => r.spO2)
        .where((v) => v >= 70 && v <= 100)
        .toList();
    final weightValues = recent
        .map((r) => r.bodyWeight)
        .where((v) => v > 25 && v < 200)
        .toList();

    final meanSys = _mean(sysValues, fallback: 112.0);
    final stdSys = _stdDev(sysValues, meanSys);
    final meanDia = _mean(diaValues, fallback: 72.0);
    final stdDia = _stdDev(diaValues, meanDia);
    final meanSpo2 = _mean(spo2Values, fallback: 98.0);
    final meanWeight =
        weightValues.isEmpty ? null : _mean(weightValues, fallback: 60.0);

    final latestSys = currentSystolic ?? (sysValues.isNotEmpty ? sysValues.last : meanSys);
    final latestDia = currentDiastolic ?? (diaValues.isNotEmpty ? diaValues.last : meanDia);
    final bpDrift = sysValues.isEmpty ? 0.0 : (latestSys - meanSys);
    final diaDrift = diaValues.isEmpty ? 0.0 : (latestDia - meanDia);

    double weightDelta = 0.0;
    if (weightValues.isNotEmpty) {
      final latestW = currentWeightKg ?? weightValues.last;
      weightDelta = latestW - weightValues.first;
    }

    // Flag personal drift if systolic jumped >= +15 mmHg above personal rolling
    // baseline (even when < 140/90) or >= +10 mmHg diastolic drift or > 2 sigma.
    final bool hasDriftAlert = bpDrift >= 15.0 ||
        diaDrift >= 10.0 ||
        (sysValues.length >= 3 && stdSys > 1.5 && bpDrift >= (2.0 * stdSys).clamp(12.0, 25.0));

    return RollingVitalsBaseline(
      meanSystolic: meanSys,
      stdSystolic: stdSys,
      meanDiastolic: meanDia,
      stdDiastolic: stdDia,
      meanSpo2: meanSpo2,
      meanWeightKg: meanWeight,
      weightDelta7dKg: weightDelta,
      bpDriftDelta: bpDrift,
      diastolicDriftDelta: diaDrift,
      sampleCount: recent.length,
      hasPersonalDriftAlert: hasDriftAlert,
    );
  }

  /// Stores a vitals reading in the local 7-day cache for baseline tracking.
  Future<void> cacheReading(VitalsReading reading) async {
    final memList = _memoryFallback.putIfAbsent(reading.patientId, () => []);
    memList.removeWhere((e) => e.id == reading.id);
    memList.add(reading);

    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final key = 'dt_vitals_${reading.patientId}';
      final existing = await _loadWebReadings(reading.patientId);
      existing.removeWhere((e) => e.id == reading.id);
      existing.add(reading);
      await prefs.setString(
        key,
        jsonEncode(existing.map((e) => e.toJson()).toList()),
      );
      return;
    }

    final db = await _ensureDb();
    if (db == null) return;
    await db.insert(
      'vitals_7d_cache',
      {
        'id': reading.id.isNotEmpty
            ? reading.id
            : 'v_${reading.recordedAt.millisecondsSinceEpoch}',
        'patient_id': reading.patientId,
        'recorded_at': reading.recordedAt.toIso8601String(),
        'payload_json': jsonEncode(reading.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Fetches the mother's last 7 days of vitals from Supabase (if configured)
  /// merged with offline local cache.
  Future<List<VitalsReading>> loadLast7DaysReadings(String patientId) async {
    final Map<String, VitalsReading> merged = {};

    // 1. Load local offline cache
    final local = kIsWeb
        ? await _loadWebReadings(patientId)
        : await _loadSqfliteReadings(patientId);
    for (final r in local) {
      merged[r.id.isNotEmpty ? r.id : r.recordedAt.toIso8601String()] = r;
    }

    // 2. Refresh from Supabase if available
    final client = SupabaseService.clientOrNull;
    if (client != null && patientId.isNotEmpty) {
      try {
        final since =
            DateTime.now().toUtc().subtract(const Duration(days: 7)).toIso8601String();
        final rows = await client
            .from(ChiguruSchema.vitalsLogsTable)
            .select()
            .eq('patient_id', patientId)
            .gte('recorded_at', since)
            .order('recorded_at', ascending: true);

        for (final row in rows) {
          final r = VitalsReading.fromJson(Map<String, dynamic>.from(row));
          final key = r.id.isNotEmpty ? r.id : r.recordedAt.toIso8601String();
          merged[key] = r;
          await cacheReading(r);
        }
      } catch (e) {
        debugPrint('PersonalBaselineEngine Supabase fetch skipped: $e');
      }
    }

    final list = merged.values.toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return list;
  }

  /// Queries external `hr_anomaly_alerts` (Teammate 1 microservice output) if
  /// present in Supabase, falling back to latest heartRate Z-proxy from vitals.
  Future<double?> fetchLatestHrAnomalyScore(
    String patientId,
    List<VitalsReading> recentReadings,
  ) async {
    final client = SupabaseService.clientOrNull;
    if (client != null && patientId.isNotEmpty) {
      try {
        final rows = await client
            .from('hr_anomaly_alerts')
            .select()
            .eq('patient_id', patientId)
            .order('created_at', ascending: false)
            .limit(1);
        if (rows.isNotEmpty) {
          final row = Map<String, dynamic>.from(rows.first);
          final score = row['anomaly_score'] ?? row['risk_score'] ?? row['score'];
          if (score != null) {
            final numVal = (score as num).toDouble();
            return (numVal > 1.0 ? numVal / 100.0 : numVal).clamp(0.0, 1.0);
          }
        }
      } catch (_) {
        // Table may not exist yet in offline/local setups; fall back below.
      }
    }

    final hrValues = recentReadings.map((r) => r.heartRate).whereType<double>().toList();
    if (hrValues.isEmpty) return null;
    final latestHr = hrValues.last;
    if (latestHr >= 120 || latestHr <= 50) return 0.82;
    if (latestHr >= 105 || latestHr <= 56) return 0.48;
    return 0.12;
  }

  Future<List<VitalsReading>> _loadSqfliteReadings(String patientId) async {
    final db = await _ensureDb();
    if (db == null) {
      return List<VitalsReading>.from(_memoryFallback[patientId] ?? const []);
    }
    final rows = await db.query(
      'vitals_7d_cache',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'recorded_at ASC',
    );
    return rows
        .map((r) => VitalsReading.fromJson(
            jsonDecode(r['payload_json'] as String) as Map<String, dynamic>))
        .toList();
  }

  Future<List<VitalsReading>> _loadWebReadings(String patientId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('dt_vitals_$patientId');
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .whereType<Map>()
          .map((e) => VitalsReading.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  double _mean(List<double> values, {required double fallback}) {
    if (values.isEmpty) return fallback;
    return values.reduce((a, b) => a + b) / values.length;
  }

  double _stdDev(List<double> values, double mean) {
    if (values.length < 2) return 0.0;
    final variance = values
            .map((v) => math.pow(v - mean, 2).toDouble())
            .reduce((a, b) => a + b) /
        values.length;
    return math.sqrt(variance);
  }
}
