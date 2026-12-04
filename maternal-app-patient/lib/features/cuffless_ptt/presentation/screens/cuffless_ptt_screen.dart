import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/services/pulse_transit_time_engine.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/user_digital_twin_repository.dart';
import 'package:chiguru_app_interface/features/monitoring/models/esp32_sensor_reading.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_http_polling_service.dart';
import 'package:chiguru_app_interface/features/monitoring/services/kick_labor_telemetry_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Strictly ESP32-only Cuffless PTT Blood Pressure screen.
/// Computes SBP/DBP exclusively from live synchronized ESP32 AD8232 ECG + PPG
/// streams (`GET http://192.168.4.1/data`) via `chiguru_sensor_telemetry_1d.tflite`.
class CufflessPttScreen extends StatefulWidget {
  const CufflessPttScreen({
    super.key,
    this.pollingService,
  });

  final Esp32HttpPollingService? pollingService;

  @override
  State<CufflessPttScreen> createState() => _CufflessPttScreenState();
}

class _CufflessPttScreenState extends State<CufflessPttScreen> {
  late final Esp32HttpPollingService _polling;
  late final bool _ownsPolling;
  final KickLaborTelemetryService _telemetry = KickLaborTelemetryService();
  final List<FlSpot> _ppgSpots = [];
  int _lastPacketCount = 0;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _ownsPolling = widget.pollingService == null;
    _polling = widget.pollingService ?? Esp32HttpPollingService();
    _polling.addListener(_onPollingUpdate);
    unawaited(_initCalibration());
  }

  @override
  void dispose() {
    _polling.removeListener(_onPollingUpdate);
    _polling.stopPolling();
    if (_ownsPolling) {
      _polling.dispose();
    }
    super.dispose();
  }

  Future<void> _initCalibration() async {
    final pid = LocalAuthService.effectivePatientId ?? 'local_patient';
    await PulseTransitTimeEngine.instance.calibrateFromPersonalBaseline(pid);
    await _telemetry.init();
    if (mounted) setState(() {});
  }

  void _onPollingUpdate() {
    final reading = _polling.latestReading;
    if (reading != null && _polling.packetCount != _lastPacketCount) {
      _lastPacketCount = _polling.packetCount;
      unawaited(_ingestPacket(reading));
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _ingestPacket(Esp32SensorReading reading) async {
    await _telemetry.ingest(reading);
    _ppgSpots.add(
      FlSpot(_ppgSpots.length.toDouble(), reading.ppgSignal.toDouble()),
    );
    if (_ppgSpots.length > 60) {
      _ppgSpots.removeAt(0);
    }
    _saved = false;
    if (mounted) setState(() {});
  }

  Future<void> _showCalibrationDialog() async {
    final sysCtrl = TextEditingController(
      text: PulseTransitTimeEngine.instance.calibratedSbp.toStringAsFixed(0),
    );
    final diaCtrl = TextEditingController(
      text: PulseTransitTimeEngine.instance.calibratedDbp.toStringAsFixed(0),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Calibrate with Oscillometric Cuff'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: sysCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Cuff Systolic BP (mmHg)'),
            ),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Cuff Diastolic BP (mmHg)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      PulseTransitTimeEngine.instance.calibrateFromCuff(
        cuffSystolicBp: double.tryParse(sysCtrl.text) ?? 116.0,
        cuffDiastolicBp: double.tryParse(diaCtrl.text) ?? 75.0,
        measuredPttMs: PulseTransitTimeEngine.instance.calibratedPttMs,
      );
      if (mounted) setState(() {});
    }
  }

  Future<void> _saveToDigitalTwin() async {
    final sbp = _telemetry.cufflessSbpMmHg;
    final dbp = _telemetry.cufflessDbpMmHg;
    if (sbp == null || dbp == null || _saved) return;

    final pid = LocalAuthService.effectivePatientId ?? 'local_patient';
    final reading = CufflessPttReading(
      id: 'ptt_${DateTime.now().millisecondsSinceEpoch}',
      patientId: pid,
      recordedByUserId: LocalAuthService.currentUserId,
      recordedAt: DateTime.now().toUtc(),
      pttMilliseconds: PulseTransitTimeEngine.instance.calibratedPttMs,
      pulseWaveVelocityMs: 3.4,
      estimatedSystolicBp: sbp,
      estimatedDiastolicBp: dbp,
      arterialStiffnessIndex: 0.45,
      calibrationSource: PulseTransitTimeEngine.instance.calibrationSource,
    );
    await PulseTransitTimeEngine.instance.saveAndFeedDigitalTwin(reading);
    UserDigitalTwinRepository.instance.notifyBackendRecordChanged(
      uid: pid,
      attribution:
          'Synced ESP32 PTT BP (${sbp.toStringAsFixed(0)}/${dbp.toStringAsFixed(0)} mmHg)',
    );
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cuffless PTT BP saved to Baseline & Digital Twin'),
        backgroundColor: AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sbp = _telemetry.cufflessSbpMmHg;
    final dbp = _telemetry.cufflessDbpMmHg;
    final hasValidBp = sbp != null && dbp != null;
    final isPolling = _polling.isPolling;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Cuffless PTT Blood Pressure (ESP32 Prototype)'),
        actions: [
          IconButton(
            tooltip: 'Cuff Calibration',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showCalibrationDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cuffless PTT Blood Pressure (ESP32 Prototype)',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasValidBp
                          ? '${sbp.toStringAsFixed(0)} / ${dbp.toStringAsFixed(0)} mmHg'
                          : '--',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: hasValidBp
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hasValidBp
                          ? _telemetry.pttStatus
                          : 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPolling
                              ? AppColors.riskCriticalP0
                              : AppColors.accent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isPolling
                            ? _polling.stopPolling
                            : _polling.startPolling,
                        icon: Icon(
                            isPolling ? Icons.stop_rounded : Icons.wifi_rounded),
                        label: Text(
                          isPolling
                              ? 'Disconnect ESP32 Stream'
                              : 'Connect ESP32 (FSR-Monitor)',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Synchronized ESP32 AD8232 ECG (Red) & PPG (Blue)',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 160,
                      child: _telemetry.ecgSpots.length < 2
                          ? const Center(
                              child: Text(
                                'Connect ESP32 ECG + PPG sensors for cuffless PTT BP',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          : LineChart(
                              LineChartData(
                                titlesData: const FlTitlesData(show: false),
                                gridData: const FlGridData(show: true),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _telemetry.ecgSpots,
                                    isCurved: true,
                                    color: Colors.redAccent,
                                    barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                  ),
                                  if (_ppgSpots.length >= 2)
                                    LineChartBarData(
                                      spots: _ppgSpots,
                                      isCurved: true,
                                      color: Colors.blueAccent,
                                      barWidth: 2,
                                      dotData: const FlDotData(show: false),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasValidBp) ...[
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _saved ? null : _saveToDigitalTwin,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(_saved
                    ? 'Synced to Digital Twin'
                    : 'Save & Sync BP to Digital Twin'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
