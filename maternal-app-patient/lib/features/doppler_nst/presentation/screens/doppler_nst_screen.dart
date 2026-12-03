import 'dart:async';
import 'dart:convert';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/doppler_nst/services/doppler_nst_analyzer_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class DopplerNstScreen extends StatefulWidget {
  const DopplerNstScreen({super.key});

  @override
  State<DopplerNstScreen> createState() => _DopplerNstScreenState();
}

class _DopplerNstScreenState extends State<DopplerNstScreen> {
  bool _useSimulatedStream = true;
  String _simScenario = 'reactive';
  bool _isRunning = false;
  bool _saved = false;

  final List<double> _rollingFhrStrip = [];
  DopplerNstResult? _latestResult;

  WebSocketChannel? _wsChannel;
  StreamSubscription? _wsSub;
  Timer? _simTimer;
  final List<double> _wsEnvelopeBuffer = [];

  @override
  void initState() {
    super.initState();
    _runSingleAnalysisWindow();
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    _wsSub?.cancel();
    _wsChannel?.sink.close();
    super.dispose();
  }

  Future<void> _runSingleAnalysisWindow() async {
    final env = DopplerNstAnalyzerService.generateSimulatedEnvelope(
      scenario: _simScenario,
    );
    final res = await DopplerNstAnalyzerService.instance.analyzeEnvelope(
      env,
      isSimulatedSource: true,
    );
    if (!mounted) return;
    setState(() {
      _latestResult = res;
      _saved = false;
      _rollingFhrStrip.addAll(res.fhrTraceBpm);
      if (_rollingFhrStrip.length > 60) {
        _rollingFhrStrip.removeRange(0, _rollingFhrStrip.length - 60);
      }
    });
  }

  void _toggleStream() {
    if (_isRunning) {
      _simTimer?.cancel();
      _wsSub?.cancel();
      _wsChannel?.sink.close();
      setState(() => _isRunning = false);
      return;
    }

    setState(() {
      _isRunning = true;
      _saved = false;
    });

    if (_useSimulatedStream) {
      _simTimer?.cancel();
      _simTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        _runSingleAnalysisWindow();
      });
    } else {
      // Connect to Teammate 1 Doppler WebSocket stream (`doppler_waveform`)
      try {
        _wsChannel = WebSocketChannel.connect(Uri.parse('ws://192.168.4.1:81'));
        _wsSub = _wsChannel!.stream.listen(
          (msg) async {
            try {
              final data = jsonDecode(msg.toString());
              if (data is Map && data['doppler_waveform'] is List) {
                final chunk = (data['doppler_waveform'] as List)
                    .map((e) => (e as num).toDouble())
                    .toList();
                _wsEnvelopeBuffer.addAll(chunk);
                if (_wsEnvelopeBuffer.length >= 1000) {
                  final win = _wsEnvelopeBuffer.sublist(0, 1000);
                  _wsEnvelopeBuffer.removeRange(0, 500);
                  final res = await DopplerNstAnalyzerService.instance
                      .analyzeEnvelope(win, isSimulatedSource: false);
                  if (!mounted) return;
                  setState(() {
                    _latestResult = res;
                    _rollingFhrStrip.addAll(res.fhrTraceBpm);
                    if (_rollingFhrStrip.length > 60) {
                      _rollingFhrStrip.removeRange(
                          0, _rollingFhrStrip.length - 60);
                    }
                  });
                }
              }
            } catch (_) {}
          },
          onError: (_) {
            if (mounted) {
              setState(() => _isRunning = false);
            }
          },
        );
      } catch (_) {
        setState(() => _isRunning = false);
      }
    }
  }

  Future<void> _saveStrip() async {
    final res = _latestResult;
    if (res == null || _saved) return;
    await DopplerNstAnalyzerService.instance.saveAndSync(res);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.nstClassification == NstClassification.decelerationAlert
              ? 'Deceleration alert synced & P0 SOS broadcasted!'
              : 'NST strip (${res.nstClassification.wireValue}) synced to Doctor.',
        ),
        backgroundColor:
            res.nstClassification == NstClassification.decelerationAlert
                ? Colors.red.shade700
                : AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = _latestResult;
    final statusColor = switch (res?.nstClassification) {
      NstClassification.decelerationAlert => Colors.red.shade700,
      NstClassification.sinusoidal => Colors.red.shade700,
      NstClassification.nonReactive => Colors.deepOrange,
      _ => AppColors.tealAccent,
    };

    final spots = List.generate(
      _rollingFhrStrip.length,
      (i) => FlSpot(i.toDouble(), _rollingFhrStrip[i]),
    );

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Acoustic Doppler NST Analyzer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            SwitchListTile(
              title: const Text('Demo Simulated Doppler Stream'),
              subtitle: Text(
                _useSimulatedStream
                    ? 'Synthetic 100 Hz fetal + maternal Doppler envelope'
                    : 'Hardware WebSocket ws://192.168.4.1:81 (doppler_waveform)',
              ),
              value: _useSimulatedStream,
              onChanged: _isRunning
                  ? null
                  : (v) => setState(() => _useSimulatedStream = v),
            ),
            if (_useSimulatedStream) ...[
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Reactive NST'),
                    selected: _simScenario == 'reactive',
                    onSelected: (_) {
                      setState(() => _simScenario = 'reactive');
                      _runSingleAnalysisWindow();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Non-Reactive'),
                    selected: _simScenario == 'non_reactive',
                    onSelected: (_) {
                      setState(() => _simScenario = 'non_reactive');
                      _runSingleAnalysisWindow();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Deceleration Alert'),
                    selected: _simScenario == 'deceleration',
                    onSelected: (_) {
                      setState(() => _simScenario = 'deceleration');
                      _runSingleAnalysisWindow();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            // Hospital-grade pink/grid 20-minute NST strip chart
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5), // Hospital pink CTG paper tint
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.pink.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '20-Min NST Strip (110–160 BPM Normal Band)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade900,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      if (res != null)
                        Chip(
                          label: Text(
                            res.nstClassification.wireValue.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: statusColor,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        minY: 70,
                        maxY: 190,
                        rangeAnnotations: RangeAnnotations(
                          horizontalRangeAnnotations: [
                            HorizontalRangeAnnotation(
                              y1: 110,
                              y2: 160,
                              color: Colors.green.withValues(alpha: 0.14),
                            ),
                          ],
                        ),
                        gridData: FlGridData(
                          show: true,
                          horizontalInterval: 20,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: Colors.pink.withValues(alpha: 0.25),
                            strokeWidth: 0.8,
                          ),
                          getDrawingVerticalLine: (_) => FlLine(
                            color: Colors.pink.withValues(alpha: 0.2),
                            strokeWidth: 0.8,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 30,
                              reservedSize: 34,
                              getTitlesWidget: (v, _) => Text(
                                '${v.toInt()}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots.isEmpty
                                ? const [FlSpot(0, 140), FlSpot(1, 140)]
                                : spots,
                            isCurved: true,
                            color: Colors.pink.shade800,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, _, __, ___) {
                                final isDecel = spot.y < 110;
                                return FlDotCirclePainter(
                                  radius: isDecel ? 4 : 2,
                                  color: isDecel
                                      ? Colors.red
                                      : Colors.pink.shade800,
                                  strokeWidth: 0,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (res != null)
              Row(
                children: [
                  Expanded(
                    child: _NstMetricCard(
                      label: 'Baseline FHR',
                      value: '${res.baselineFhrBpm.toStringAsFixed(0)} BPM',
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _NstMetricCard(
                      label: 'STV',
                      value: '${res.shortTermVariabilityMs.toStringAsFixed(1)} ms',
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _NstMetricCard(
                      label: 'Accel / Decel',
                      value: '${res.accelerationsCount} / ${res.decelerationsCount}',
                      color: res.decelerationsCount > 0
                          ? Colors.red.shade700
                          : AppColors.tealAccent,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleStream,
                    icon: Icon(
                        _isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
                    label: Text(_isRunning ? 'Stop NST Stream' : 'Start NST Stream'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isRunning ? Colors.red.shade600 : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saved || res == null ? null : _saveStrip,
                    icon: Icon(_saved
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_upload_rounded),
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

class _NstMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NstMetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
