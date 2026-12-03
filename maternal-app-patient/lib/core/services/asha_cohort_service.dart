import 'dart:convert';

import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chiguru_app_interface/core/platform/sqflite_web_stub.dart' if (dart.library.io) 'package:sqflite/sqflite.dart';

/// Manages the cohort of mothers assigned to an ASHA / Middle Health Worker.
/// Syncs from Supabase (`asha_assignments` + `profiles`) and caches offline in
/// Sqflite (mobile/desktop) or SharedPreferences (Web).
class AshaCohortService implements IAshaCohortRepository {
  static final AshaCohortService instance = AshaCohortService._();
  AshaCohortService._();

  Database? _db;
  final Map<String, List<MaternalProfile>> _memoryFallback = {};

  Future<Database?> _ensureDb() async {
    if (kIsWeb) return null;
    if (_db != null) return _db;
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'asha_cohort_cache.db');
      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS cohort_cache (
            asha_worker_id TEXT NOT NULL,
            patient_id TEXT NOT NULL,
            payload_json TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (asha_worker_id, patient_id)
          )
        ''');
        },
      );
      return _db;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<MaternalProfile>> fetchAssignedMothers(String ashaWorkerId) async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      return getCachedAssignedMothers(ashaWorkerId);
    }

    try {
      // 1. Primary path: query `asha_assignments`
      final assignments = await client
          .from(ChiguruSchema.ashaAssignmentsTable)
          .select('patient_id')
          .eq('asha_worker_id', ashaWorkerId)
          .eq('status', 'active');

      final assignedIds = List<Map<String, dynamic>>.from(assignments)
          .map((row) => row['patient_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();

      List<dynamic> rows;
      if (assignedIds.isNotEmpty) {
        rows = await client
            .from(ChiguruSchema.profilesTable)
            .select()
            .inFilter('id', assignedIds);
      } else {
        // 2. Fallback: profiles tagged with `asha_worker_id`, or all patient profiles
        final direct = await client
            .from(ChiguruSchema.profilesTable)
            .select()
            .eq('role', ChiguruUserRole.patient.dbValue)
            .eq('asha_worker_id', ashaWorkerId);

        if (List.from(direct).isNotEmpty) {
          rows = direct;
        } else {
          rows = await client
              .from(ChiguruSchema.profilesTable)
              .select()
              .eq('role', ChiguruUserRole.patient.dbValue);
        }
      }

      final mothers = List<Map<String, dynamic>>.from(rows)
          .map(MaternalProfile.fromJson)
          .toList();
      await cacheAssignedMothers(ashaWorkerId, mothers);
      return mothers;
    } catch (e) {
      debugPrint('AshaCohortService fetch fallback to offline cache: $e');
      return getCachedAssignedMothers(ashaWorkerId);
    }
  }

  @override
  Future<List<MaternalProfile>> getCachedAssignedMothers(
      String ashaWorkerId) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('asha_cohort_$ashaWorkerId');
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => MaternalProfile.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final db = await _ensureDb();
    if (db == null) {
      return List<MaternalProfile>.from(_memoryFallback[ashaWorkerId] ?? const []);
    }
    final rows = await db.query(
      'cohort_cache',
      where: 'asha_worker_id = ?',
      whereArgs: [ashaWorkerId],
    );
    return rows
        .map((r) => MaternalProfile.fromJson(
            jsonDecode(r['payload_json'] as String) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheAssignedMothers(
      String ashaWorkerId, List<MaternalProfile> mothers) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'asha_cohort_$ashaWorkerId',
        jsonEncode(mothers.map((m) => m.toJson()).toList()),
      );
      return;
    }

    _memoryFallback[ashaWorkerId] = List<MaternalProfile>.from(mothers);

    final db = await _ensureDb();
    if (db == null) return;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.transaction((txn) async {
      await txn.delete(
        'cohort_cache',
        where: 'asha_worker_id = ?',
        whereArgs: [ashaWorkerId],
      );
      for (final m in mothers) {
        await txn.insert(
          'cohort_cache',
          {
            'asha_worker_id': ashaWorkerId,
            'patient_id': m.id,
            'payload_json': jsonEncode(m.toJson()),
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
