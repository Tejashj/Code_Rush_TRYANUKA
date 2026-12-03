import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/services/pulse_transit_time_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CufflessPttScreen extends StatefulWidget {
  const CufflessPttScreen({super.key});

  @override
  State<CufflessPttScreen> createState() => _CufflessPttScreenState();
}

class _CufflessPttScreenState extends State<CufflessPttScreen> {
  double _simPttMs = 220.0;
  List<double> _ecg = [];
  List<double> _ppg = [];
  CufflessPttReading? _reading;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _initAndRun();
  }

  Future<void> _initAndRun() async {
    final pid = LocalAuthService.effectivePatientId ?? 'local_patient';
    await PulseTransitTimeEngine.instance.calibrateFromPersonalBaseline(pid);
    _recompute(_simPttMs);
  }

  void _recompute(double targetPttMs) {
    final pid = LocalAuthService.effectivePatientId ?? 'local_patient';
    final (ecg, ppg) = PulseTransitTimeEngine.generateSimulatedEcgPpgPair(
      targetPttMs: targetPttMs,
    );
    final reading = PulseTransitTimeEngine.instance.computeReading(
      ecgSamples: ecg,
      ppgSamples: ppg,
      patientId: pid,
    );
    setState(() {
      _simPttMs = targetPttMs;
      _ecg = ecg.take(300).toList();
      _ppg = ppg.take(300).toList();
      _reading = reading;
      _saved = false;
    });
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
              decoration: const InputDecoration(labelText: 'Cuff Systolic BP (mmHg)'),
            ),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cuff Diastolic BP (mmHg)'),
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
            child: const Text('Calibrate'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final s = double.tryParse(sysCtrl.text) ?? 118.0;
      final d = double.tryParse(diaCtrl.text) ?? 76.0;
      PulseTransitTimeEngine.instance.calibrateFromCuff(
        cuffSystolicBp: s,
        cuffDiastolicBp: d,
        measuredPttMs: _reading?.pttMilliseconds ?? _simPttMs,
      );
      _recompute(_simPttMs);
    }
  }

  Future<void> _saveToDigitalTwin() async {
    final r = _reading;
    if (r == null || _saved) return;
    await PulseTransitTimeEngine.instance.saveAndFeedDigitalTwin(r);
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
    final r = _reading;
    final ecgSpots = List.generate(
      _ecg.length,
      (i) => FlSpot(i.toDouble(), _ecg[i]),
    );
    final ppgSpots = List.generate(
      _ppg.length,
      (i) => FlSpot(i.toDouble(), _ppg[i]),
    );

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Cuffless PTT Blood Pressure'),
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
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ECG R-Peak (Blue) -> PPG Arrival Delay (Red)',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 170,
                      child: LineChart(
                        LineChartData(
                          titlesData: const FlTitlesData(show: false),
                          gridData: const FlGridData(show: true),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: ecgSpots.isEmpty
                                  ? const [FlSpot(0, 0), FlSpot(1, 0)]
                                  : ecgSpots,
                              isCurved: false,
                              color: Colors.blueAccent,
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                            ),
                            LineChartBarData(
                              spots: ppgSpots.isEmpty
                                  ? const [FlSpot(0, 0), FlSpot(1, 0)]
                                  : ppgSpots,
                              isCurved: true,
                              color: Colors.redAccent,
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
            if (r != null)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${r.estimatedSystolicBp.toStringAsFixed(0)}/${r.estimatedDiastolicBp.toStringAsFixed(0)} mmHg',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: r.estimatedSystolicBp >= 140
                                  ? Colors.red.shade700
                                  : AppColors.primary,
                            ),
                          ),
                          const Spacer(),
                          Chip(label: Text('${r.pttMilliseconds} ms PTT')),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'PWV: ${r.pulseWaveVelocityMs} m/s • Arterial Stiffness: ${r.arterialStiffnessIndex} • Source: ${r.calibrationSource}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Normal PTT (225 ms)'),
                  onPressed: () => _recompute(225.0),
                ),
                ActionChip(
                  label: const Text('Stiff / Hypertensive PTT (145 ms)'),
                  onPressed: () => _recompute(145.0),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showCalibrationDialog,
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Cuff Calibrate'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saved || r == null ? null : _saveToDigitalTwin,
                    icon: Icon(_saved
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_upload_rounded),
                    label: Text(_saved ? 'Synced' : 'Save & Sync'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
