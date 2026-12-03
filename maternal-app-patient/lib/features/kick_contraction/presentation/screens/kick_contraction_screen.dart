import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/kick_contraction/services/kick_contraction_monitor_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class KickContractionScreen extends StatefulWidget {
  const KickContractionScreen({super.key});

  @override
  State<KickContractionScreen> createState() => _KickContractionScreenState();
}

class _KickContractionScreenState extends State<KickContractionScreen> {
  bool _isMonitoring = false;
  bool _saved = false;
  DateTime _sessionStart = DateTime.now();
  int _kickCount = 0;
  final List<DateTime> _contractions = [];
  String _lastClassified = 'Idle';

  final List<List<double>> _accelBuffer = [];
  final List<FlSpot> _zSpots = [];
  int _sampleIdx = 0;
  StreamSubscription<UserAccelerometerEvent>? _accelSub;
  Timer? _simTimer;

  @override
  void dispose() {
    _accelSub?.cancel();
    _simTimer?.cancel();
    super.dispose();
  }

  void _toggleMonitoring() {
    if (_isMonitoring) {
      _accelSub?.cancel();
      _simTimer?.cancel();
      setState(() => _isMonitoring = false);
      return;
    }

    setState(() {
      _isMonitoring = true;
      _saved = false;
      _sessionStart = DateTime.now();
    });

    if (!kIsWeb) {
      try {
        _accelSub = userAccelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 50),
        ).listen((event) {
          _pushSample([event.x, event.y, event.z]);
        }, onError: (_) {
          _startSimStream();
        });
        return;
      } catch (_) {}
    }
    _startSimStream();
  }

  void _startSimStream() {
    _simTimer?.cancel();
    _simTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final t = _sampleIdx / 20.0;
      _pushSample([0.04, 0.03, 0.05 * (t % 2 == 0 ? 1 : -1)]);
    });
  }

  Future<void> _pushSample(List<double> xyz) async {
    _accelBuffer.add(xyz);
    _sampleIdx++;
    if (!mounted) return;
    setState(() {
      _zSpots.add(FlSpot(_sampleIdx.toDouble(), xyz[2]));
      if (_zSpots.length > 80) _zSpots.removeAt(0);
    });

    if (_accelBuffer.length >= 300) {
      final win = List<List<double>>.from(_accelBuffer.sublist(0, 300));
      _accelBuffer.removeRange(0, 150);
      await _classifyAndRecord(win);
    }
  }

  Future<void> _simulateEvent(AbdominalMotionClass type) async {
    final win = KickContractionMonitorService.generateSimulatedWindow(
      eventType: type,
    );
    if (mounted) {
      setState(() {
        _zSpots.clear();
        for (int i = 0; i < win.length; i += 4) {
          _zSpots.add(FlSpot(i.toDouble(), win[i][2]));
        }
      });
    }
    await _classifyAndRecord(win);
  }

  Future<void> _classifyAndRecord(List<List<double>> win) async {
    final cls =
        await KickContractionMonitorService.instance.classifyWindow(win);
    if (!mounted) return;
    setState(() {
      _saved = false;
      switch (cls) {
        case AbdominalMotionClass.fetalKick:
          _kickCount++;
          _lastClassified = 'Fetal Kick Detected';
        case AbdominalMotionClass.uterineContraction:
          _contractions.add(DateTime.now());
          _lastClassified = 'Uterine Contraction Detected';
        case AbdominalMotionClass.maternalMotion:
          _lastClassified = 'Maternal Motion Filtered';
      }
    });
  }

  Future<void> _saveSession() async {
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    final elapsedMin = DateTime.now()
        .difference(_sessionStart)
        .inSeconds
        .clamp(60, 14400) /
        60.0;
    final log = KickContractionMonitorService.instance.buildSessionLog(
      patientId: patientId,
      sessionStart: _sessionStart,
      durationMinutes: elapsedMin,
      fetalKickCount: _kickCount,
      contractionTimestamps: _contractions,
    );
    await KickContractionMonitorService.instance.saveAndSync(log);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved: $_kickCount kicks, ${_contractions.length} contractions (${log.laborStageInference.wireValue})',
        ),
        backgroundColor: AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    final previewLog = KickContractionMonitorService.instance.buildSessionLog(
      patientId: patientId,
      sessionStart: _sessionStart,
      durationMinutes: 15,
      fetalKickCount: _kickCount,
      contractionTimestamps: _contractions,
    );

    final stageColor = switch (previewLog.laborStageInference) {
      LaborStageInference.activeLabor => Colors.red.shade700,
      LaborStageInference.prodromal => Colors.deepOrange,
      LaborStageInference.braxtonHicks => Colors.amber.shade800,
      LaborStageInference.quiescent => AppColors.tealAccent,
    };

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Kick & Contraction TCN Monitor'),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Abdominal Z-Axis Telemetry ($_lastClassified)',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        Chip(
                          label: Text(
                            previewLog.laborStageInference.wireValue
                                .toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: stageColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 160,
                      child: LineChart(
                        LineChartData(
                          titlesData: const FlTitlesData(show: false),
                          gridData: const FlGridData(show: true),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _zSpots.isEmpty
                                  ? const [FlSpot(0, 0), FlSpot(1, 0)]
                                  : _zSpots,
                              isCurved: true,
                              color: AppColors.primary,
                              barWidth: 2.5,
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _CounterBox(
                    title: 'Fetal Kicks',
                    value: '$_kickCount',
                    subtitle: 'Target: >= 10 / 2h',
                    color: AppColors.tealAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CounterBox(
                    title: 'Contractions',
                    value: '${_contractions.length}',
                    subtitle: previewLog.avgContractionIntervalSec > 0
                        ? 'Every ${(previewLog.avgContractionIntervalSec / 60).toStringAsFixed(1)} min'
                        : 'No cadence yet',
                    color: stageColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('Simulate Fetal Kick'),
                  onPressed: () =>
                      _simulateEvent(AbdominalMotionClass.fetalKick),
                ),
                ActionChip(
                  label: const Text('Simulate Contraction'),
                  onPressed: () =>
                      _simulateEvent(AbdominalMotionClass.uterineContraction),
                ),
                ActionChip(
                  label: const Text('Simulate Walk (Filter)'),
                  onPressed: () =>
                      _simulateEvent(AbdominalMotionClass.maternalMotion),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleMonitoring,
                    icon: Icon(_isMonitoring
                        ? Icons.stop_rounded
                        : Icons.sensors_rounded),
                    label: Text(_isMonitoring
                        ? 'Stop Sensor Stream'
                        : 'Start Abdominal Monitor'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isMonitoring
                          ? Colors.red.shade600
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saved ? null : _saveSession,
                    icon: Icon(_saved
                        ? Icons.cloud_done_rounded
                        : Icons.save_alt_rounded),
                    label: Text(_saved ? 'Synced' : 'Save & Sync'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterBox extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _CounterBox({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          Text(subtitle, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
