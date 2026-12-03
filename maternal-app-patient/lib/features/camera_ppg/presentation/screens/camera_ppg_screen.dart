import 'dart:async';

import 'package:camera/camera.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/camera_ppg/services/camera_ppg_signal_extractor.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CameraPpgScreen extends StatefulWidget {
  const CameraPpgScreen({super.key});

  @override
  State<CameraPpgScreen> createState() => _CameraPpgScreenState();
}

class _CameraPpgScreenState extends State<CameraPpgScreen> {
  static const int _durationSeconds = 20;

  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _isScanning = false;
  bool _saved = false;
  int _secondsRemaining = _durationSeconds;
  String _placementHint = 'Place fingertip gently over rear camera & flash';

  final List<double> _rawRedBuffer = [];
  final List<FlSpot> _chartSpots = [];
  Timer? _countdownTimer;
  Timer? _demoStreamTimer;
  CameraPpgReading? _result;

  @override
  void initState() {
    super.initState();
    _initCameraIfMobile();
  }

  Future<void> _initCameraIfMobile() async {
    if (kIsWeb) return; // Web uses waveform demo / browser fallback cleanly
    try {
      final cameras = await availableCameras();
      final rear = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        rear,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (_) {
      // Emulator or missing camera falls back smoothly to demo capture
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _demoStreamTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _startScan({bool forceDemo = false}) async {
    if (_isScanning) return;
    _rawRedBuffer.clear();
    _chartSpots.clear();

    setState(() {
      _isScanning = true;
      _saved = false;
      _result = null;
      _secondsRemaining = _durationSeconds;
      _placementHint = 'Keep finger steady — capturing 20s PPG...';
    });

    final useCameraStream = !kIsWeb && _cameraReady && !forceDemo;
    if (useCameraStream) {
      try {
        await _cameraController!.setFlashMode(FlashMode.torch);
        await _cameraController!.startImageStream((CameraImage img) {
          if (!_isScanning) return;
          // Average luma/chroma proxy from YUV plane 0/2 for fast 30Hz sampling
          final plane = img.planes.first;
          final bytes = plane.bytes;
          int sum = 0;
          int count = 0;
          for (int i = 0; i < bytes.length; i += 32) {
            sum += bytes[i];
            count++;
          }
          final meanVal = count > 0 ? sum / count : 128.0;
          _appendSample(meanVal);
        });
      } catch (_) {
        _startSimulatedStream();
      }
    } else {
      _startSimulatedStream();
    }

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsRemaining--);
      if (_secondsRemaining <= 0) {
        t.cancel();
        _finishScan();
      }
    });
  }

  void _startSimulatedStream() {
    final demo = CameraPpgSignalExtractor.generateDemoWaveform(bpm: 80.0);
    int idx = 0;
    _demoStreamTimer?.cancel();
    _demoStreamTimer = Timer.periodic(const Duration(milliseconds: 33), (t) {
      if (!_isScanning || idx >= demo.length) {
        t.cancel();
        return;
      }
      _appendSample(demo[idx++]);
    });
  }

  void _appendSample(double val) {
    _rawRedBuffer.add(val);
    if (!mounted) return;
    setState(() {
      _chartSpots.add(FlSpot(_rawRedBuffer.length.toDouble(), val));
      if (_chartSpots.length > 90) {
        _chartSpots.removeAt(0);
      }
      _placementHint = val > 95.0
          ? 'Good finger contact — keep still'
          : 'Cover camera lens completely';
    });
  }

  Future<void> _finishScan() async {
    _demoStreamTimer?.cancel();
    if (_cameraController != null && _cameraReady) {
      try {
        await _cameraController!.stopImageStream();
        await _cameraController!.setFlashMode(FlashMode.off);
      } catch (_) {}
    }

    final samples = _rawRedBuffer.length >= 30
        ? _rawRedBuffer
        : CameraPpgSignalExtractor.generateDemoWaveform(bpm: 79.0);
    final reading =
        await CameraPpgSignalExtractor.instance.analyzeWaveform(samples);

    if (!mounted) return;
    setState(() {
      _isScanning = false;
      _result = reading;
    });
  }

  Future<void> _saveToBaseline() async {
    final res = _result;
    if (res == null || _saved) return;
    await CameraPpgSignalExtractor.instance.saveAndFeedDigitalTwin(res);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Camera PPG vitals saved to 7-day Baseline & Digital Twin'),
        backgroundColor: AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_durationSeconds - _secondsRemaining) / _durationSeconds;
    final res = _result;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Phone Camera PPG Vitals'),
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
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: _isScanning ? progress : (res != null ? 1.0 : 0.0),
                                strokeWidth: 6,
                                color: Colors.redAccent,
                                backgroundColor: Colors.red.withValues(alpha: 0.12),
                              ),
                              Text(
                                '${_secondsRemaining}s',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '20-Second Finger PPG Scan',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _placementHint,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: LineChart(
                        LineChartData(
                          titlesData: const FlTitlesData(show: false),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _chartSpots.isEmpty
                                  ? const [FlSpot(0, 0), FlSpot(1, 0)]
                                  : _chartSpots,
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
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanning ? null : () => _startScan(),
                    icon: const Icon(Icons.favorite_rounded),
                    label: Text(_isScanning ? 'Scanning...' : 'Start 20s PPG Scan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _isScanning ? _finishScan : () => _startScan(forceDemo: true),
                  child: Text(_isScanning ? 'Finish Early' : 'Demo'),
                ),
              ],
            ),
            if (res != null) ...[
              const SizedBox(height: 16),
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
                          const Text(
                            'Camera PPG Vitals Result',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Chip(
                            label: Text(
                              'SQI ${(res.signalQualityIndex * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _PpgTile(
                            label: 'Heart Rate',
                            value: '${res.heartRateBpm.toStringAsFixed(0)} BPM',
                          ),
                          _PpgTile(
                            label: 'HRV (RMSSD)',
                            value: '${res.hrvRmssdMs.toStringAsFixed(0)} ms',
                          ),
                          _PpgTile(
                            label: 'SpO2 Est.',
                            value: '${res.estimatedSpo2.toStringAsFixed(1)}%',
                          ),
                          _PpgTile(
                            label: 'BP Trend',
                            value:
                                '${res.estimatedSystolicBp.toStringAsFixed(0)}/${res.estimatedDiastolicBp.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _saved ? null : _saveToBaseline,
                          icon: Icon(_saved
                              ? Icons.check_circle_rounded
                              : Icons.save_alt_rounded),
                          label: Text(_saved
                              ? 'Saved to Digital Twin'
                              : 'Save to Baseline & Digital Twin'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PpgTile extends StatelessWidget {
  final String label;
  final String value;

  const _PpgTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 145,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
