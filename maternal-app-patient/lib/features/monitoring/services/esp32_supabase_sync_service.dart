import 'dart:convert';

import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Esp32BatchUploader = Future<void> Function(
  List<Map<String, dynamic>> rows,
);

/// Buffers, validates, throttles, and offline-queues ESP32 FSR & Heart Rate
/// telemetry before syncing batches to Supabase (`esp32_fsr_hr_logs` and
/// `maternal_hr_logs`).
class Esp32SupabaseSyncService extends ChangeNotifier {
  Esp32SupabaseSyncService({
    Esp32BatchUploader? uploader,
    this.minSampleInterval = const Duration(seconds: 5),
    this.maxQueueSize = 500,
    DateTime Function()? clock,
  })  : _uploader = uploader ?? _defaultSupabaseUpload,
        _clock = clock ?? (() => DateTime.now().toUtc());

  static const String queueStorageKey = 'chiguru_esp32_fsr_hr_queue_v1';

  final Esp32BatchUploader _uploader;
  final Duration minSampleInterval;
  final int maxQueueSize;
  final DateTime Function() _clock;

  final List<Map<String, dynamic>> _queue = [];
  DateTime? _lastEnqueuedAt;
  bool _lastFsrPressed = false;
  bool _isSyncing = false;
  bool _disposed = false;
  int _syncedCount = 0;
  DateTime? _lastSyncedAt;
  String? _lastSyncError;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  int get queuedCount => _queue.length;
  int get syncedCount => _syncedCount;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get lastSyncError => _lastSyncError;
  List<Map<String, dynamic>> get pendingRows => List.unmodifiable(_queue);

  /// Heart rate is valid only when hardware reports valid BPM, electrodes are
  /// attached, and BPM falls within physiological bounds (35-220).
  static bool isValidHr(SensorDataModel data) {
    return data.isBpmDisplayValid && data.bpm >= 35 && data.bpm <= 220;
  }

  /// FSR is valid when packet is not stale and raw ADC + normalized level are valid.
  static bool isValidFsr(SensorDataModel data, {required bool isStale}) {
    return !isStale &&
        data.fsrRaw > 0 &&
        data.fsrLevel >= 0 &&
        data.fsrLevel <= 100;
  }

  /// Loads any previously persisted offline queue from [SharedPreferences].
  Future<void> loadPersistedQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(queueStorageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _queue
          ..clear()
          ..addAll(
            decoded
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e)),
          );
        _safeNotify();
      }
    } catch (e) {
      debugPrint('Esp32SupabaseSyncService loadPersistedQueue notice: $e');
    }
  }

  Future<void> _persistQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(queueStorageKey, jsonEncode(_queue));
    } catch (e) {
      debugPrint('Esp32SupabaseSyncService persist notice: $e');
    }
  }

  /// Evaluates a live [SensorDataModel] packet, applies validity and throttle
  /// gates, and enqueues a clean row if eligible. Returns `true` if enqueued.
  bool ingest(
    SensorDataModel data, {
    required bool isStale,
    String? patientId,
    String? recordedByUserId,
  }) {
    if (isStale) return false;

    final hrOk = isValidHr(data);
    final fsrOk = isValidFsr(data, isStale: isStale);
    if (!hrOk && !fsrOk) {
      _lastFsrPressed = false;
      return false;
    }

    final now = _clock();
    final fsrRisingEdge = fsrOk && !_lastFsrPressed && data.fsrPressed;
    _lastFsrPressed = fsrOk && data.fsrPressed;

    final intervalElapsed = _lastEnqueuedAt == null ||
        now.difference(_lastEnqueuedAt!) >= minSampleInterval;

    if (!fsrRisingEdge && !intervalElapsed) {
      return false;
    }

    final effectivePatientId =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';
    final effectiveRecorder =
        recordedByUserId ?? LocalAuthService.currentUserId;

    final row = <String, dynamic>{
      'id': 'esp32_${effectivePatientId}_${now.microsecondsSinceEpoch}',
      'patient_id': effectivePatientId,
      if (effectiveRecorder != null) 'recorded_by_user_id': effectiveRecorder,
      'device_id': 'esp32_fsr_monitor',
      'uptime_ms': data.uptimeMs,
      'bpm': hrOk ? data.bpm : null,
      'bpm_valid': hrOk,
      'lead_off': data.leadOff,
      'ecg_raw': hrOk ? data.ecgRaw : null,
      'ecg_signal': hrOk ? data.ecgSignal : null,
      'fsr_raw': fsrOk ? data.fsrRaw : null,
      'fsr_baseline': fsrOk ? data.fsrBaseline : null,
      'fsr_level': fsrOk ? data.fsrLevel : null,
      'fsr_pressed': fsrOk && data.fsrPressed,
      'recorded_at': data.receivedAt.toIso8601String(),
    };

    if (_queue.length >= maxQueueSize) {
      _queue.removeAt(0);
    }
    _queue.add(row);
    _lastEnqueuedAt = now;
    _safeNotify();
    _persistQueue();
    return true;
  }

  /// Attempts to flush queued telemetry rows in batches of 50 to Supabase.
  Future<int> flushQueue() async {
    if (_disposed || _isSyncing || _queue.isEmpty) return 0;

    _isSyncing = true;
    _lastSyncError = null;
    _safeNotify();

    int totalFlushed = 0;
    try {
      while (_queue.isNotEmpty) {
        final batchSize = _queue.length > 50 ? 50 : _queue.length;
        final batch = _queue.take(batchSize).toList();
        await _uploader(batch);
        _queue.removeRange(0, batchSize);
        totalFlushed += batchSize;
        _syncedCount += batchSize;
        _lastSyncedAt = _clock();
      }
      await _persistQueue();
    } catch (e) {
      _lastSyncError = e.toString();
      debugPrint('Esp32SupabaseSyncService flush deferred (offline): $e');
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
    return totalFlushed;
  }

  static Future<void> _defaultSupabaseUpload(
    List<Map<String, dynamic>> rows,
  ) async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase client unavailable (offline).');
    }
    await client.from(ChiguruSchema.esp32FsrHrLogsTable).upsert(rows);

    final validHrRows = rows
        .where((r) => r['bpm_valid'] == true && r['bpm'] != null)
        .map(
          (r) => {
            'id': 'hr_${r['id']}',
            'patient_id': r['patient_id'],
            'device_id': r['device_id'] ?? 'esp32_fsr_monitor',
            'bpm': (r['bpm'] as num).toDouble(),
            'signal_quality': 1.0,
            'recorded_at': r['recorded_at'],
          },
        )
        .toList();
    if (validHrRows.isNotEmpty) {
      await client.from('maternal_hr_logs').upsert(validHrRows);
    }
  }
}
