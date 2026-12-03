import 'dart:async';

import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/heart_rate_card.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/pressure_indicator.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/sensor_connection_status.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/sensor_debug_panel.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_sensor_service.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_supabase_sync_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Live Maternal Sensor Monitoring screen polling the ESP32 (`FSR-Monitor`
/// Wi-Fi AP at `http://192.168.4.1/data`) every 250 ms for AD8232 ECG BPM
/// and single-zone FSR pressure telemetry, while buffering valid readings to
/// Supabase (`esp32_fsr_hr_logs` / `maternal_hr_logs`).
class MaternalMonitoringScreen extends StatefulWidget {
  const MaternalMonitoringScreen({
    super.key,
    this.sensorService,
    this.syncService,
    this.fsrSensorAlignment = const Alignment(0.0, 0.22),
  });

  /// Optional injectable service for deterministic testing.
  final Esp32SensorService? sensorService;

  /// Optional injectable Supabase sync service for testing.
  final Esp32SupabaseSyncService? syncService;

  /// Configurable fixed position of the single physical FSR sensor.
  final Alignment fsrSensorAlignment;

  @override
  State<MaternalMonitoringScreen> createState() =>
      _MaternalMonitoringScreenState();
}

class _MaternalMonitoringScreenState extends State<MaternalMonitoringScreen> {
  late final Esp32SensorService _service;
  late final Esp32SupabaseSyncService _syncService;
  late final bool _ownsService;
  late final bool _ownsSyncService;
  Timer? _flushTimer;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.sensorService == null;
    _ownsSyncService = widget.syncService == null;
    _service = widget.sensorService ?? Esp32SensorService();
    _syncService = widget.syncService ?? Esp32SupabaseSyncService();

    _syncService.loadPersistedQueue();
    _service.addListener(_onSensorUpdate);
    _service.startPolling();

    _flushTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _syncService.flushQueue(),
    );
  }

  void _onSensorUpdate() {
    final data = _service.latestData;
    if (data == null) return;
    _syncService.ingest(data, isStale: _service.isStale);
  }

  @override
  void dispose() {
    _flushTimer?.cancel();
    _service.removeListener(_onSensorUpdate);
    unawaited(_syncService.flushQueue());
    _service.stopPolling();
    if (_ownsService) {
      _service.dispose();
    }
    if (_ownsSyncService) {
      _syncService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChiguruClayScaffold(
      appBar: AppBar(
        title: const Text('Live Maternal Sensor Monitor'),
        actions: [
          ListenableBuilder(
            listenable: _service,
            builder: (_, __) {
              return IconButton(
                tooltip: _service.isPolling ? 'Pause Polling' : 'Start Polling',
                icon: Icon(
                  _service.isPolling
                      ? Icons.pause_circle_outline_rounded
                      : Icons.play_circle_outline_rounded,
                ),
                onPressed: () {
                  if (_service.isPolling) {
                    _service.stopPolling();
                  } else {
                    _service.startPolling();
                  }
                },
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      body: ListenableBuilder(
        listenable: Listenable.merge([_service, _syncService]),
        builder: (context, _) {
          final data = _service.latestData;
          final isStale = _service.isStale;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SensorConnectionStatus(
                  connectionState: _service.connectionState,
                  isStale: isStale,
                  esp32Restarted: _service.esp32Restarted,
                  lastError: _service.lastError,
                  onRetry: _service.startPolling,
                ),
                const SizedBox(height: 12),
                _SupabaseTelemetrySyncBar(syncService: _syncService),
                const SizedBox(height: 14),
                PressureIndicator(
                  data: data,
                  isConnected: _service.isConnected,
                  isStale: isStale,
                  sensorAlignment: widget.fsrSensorAlignment,
                ),
                const SizedBox(height: 14),
                HeartRateCard(
                  data: data,
                  isConnected: _service.isConnected,
                  isStale: isStale,
                ),
                const SizedBox(height: 14),
                SensorDebugPanel(
                  data: data,
                  isConnected: _service.isConnected,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SupabaseTelemetrySyncBar extends StatelessWidget {
  const _SupabaseTelemetrySyncBar({required this.syncService});

  final Esp32SupabaseSyncService syncService;

  @override
  Widget build(BuildContext context) {
    final queued = syncService.queuedCount;
    final synced = syncService.syncedCount;
    final accent = queued > 0
        ? ChiguruTheme.terracottaAccent
        : ChiguruTheme.emeraldPrimary;

    return ChiguruClayCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      tint: accent,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: ChiguruClay.insetWellDecoration(
              context,
              radius: 10,
              tint: accent,
            ),
            child: Icon(
              queued > 0
                  ? Icons.cloud_upload_outlined
                  : Icons.cloud_done_outlined,
              size: 18,
              color: accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Supabase Telemetry • Synced: $synced • Queued: $queued',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: ChiguruTheme.inkPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: syncService.isSyncing || queued == 0
                ? null
                : () => syncService.flushQueue(),
            child: Text(
              syncService.isSyncing ? 'Syncing...' : 'Sync Now',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: queued == 0 ? ChiguruTheme.inkSecondary : accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
