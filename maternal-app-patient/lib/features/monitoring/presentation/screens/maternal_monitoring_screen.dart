import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/heart_rate_card.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/pressure_indicator.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/sensor_connection_status.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/sensor_debug_panel.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_sensor_service.dart';
import 'package:flutter/material.dart';

/// Live Maternal Sensor Monitoring screen polling the ESP32 (`FSR-Monitor`
/// Wi-Fi AP at `http://192.168.4.1/data`) every 250 ms for AD8232 ECG BPM
/// and single-zone FSR pressure telemetry.
class MaternalMonitoringScreen extends StatefulWidget {
  const MaternalMonitoringScreen({
    super.key,
    this.sensorService,
    this.fsrSensorAlignment = const Alignment(0.0, 0.22),
  });

  /// Optional injectable service for deterministic testing.
  final Esp32SensorService? sensorService;

  /// Configurable fixed position of the single physical FSR sensor.
  final Alignment fsrSensorAlignment;

  @override
  State<MaternalMonitoringScreen> createState() =>
      _MaternalMonitoringScreenState();
}

class _MaternalMonitoringScreenState extends State<MaternalMonitoringScreen> {
  late final Esp32SensorService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.sensorService == null;
    _service = widget.sensorService ?? Esp32SensorService();
    _service.startPolling();
  }

  @override
  void dispose() {
    _service.stopPolling();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        listenable: _service,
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
