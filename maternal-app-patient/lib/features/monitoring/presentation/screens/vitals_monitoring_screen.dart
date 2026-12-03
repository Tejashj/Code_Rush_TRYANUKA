import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/ml_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/features/camera_ppg/presentation/screens/camera_ppg_screen.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/pph_shock/presentation/screens/pph_shock_monitor_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';


class MultiSensorScreen extends StatefulWidget {
  const MultiSensorScreen({super.key});

  @override
  State<MultiSensorScreen> createState() => _MultiSensorScreenState();
}

class _MultiSensorScreenState extends State<MultiSensorScreen> {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;

  int _currentPressure = 0;
  int _bpm = 0;
  int _spo2 = 0;
  double _accelX = 0.0;
  double _accelY = 0.0;
  double _accelZ = 0.0;
  int _ecgRaw = 0;

  // Real-time rolling buffer for AD8232 ECG Graph (last 50 data points)
  final List<FlSpot> _ecgPoints = [];
  int _ecgIndex = 0;

  bool _isConnected = false;
  String _status = "Connect phone to 'ESP32-Heatmap' Wi-Fi first.";

  // ===== ML INTEGRATION =====
  final MLService _mlService = MLService();
  bool _mlReady = false;
  double _mlRiskScore = 0.0; // Strictly 0.0 - 100.0
  String _mlRiskLabel = "Initializing...";
  DateTime? _lastAlertSentAt;
  static const Duration _alertDebounce = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _initML();
  }

  Future<void> _initML() async {
    try {
      await _mlService.init();
      if (mounted) setState(() {
        _mlReady = true;
        _mlRiskLabel = "Ready";
      });
    } catch (e) {
      debugPrint("ML Init Error: ");
    }
  }

  void _runMLAnomalyDetection() {
    if (!_mlReady || _bpm <= 0) return;
    try {
      final input = VitalsInput(
        gestationalWeek: 28.0, // Constant
        systolicBp: 120.0,     // Constant
        diastolicBp: 80.0,     // Constant
        heartRate: _bpm.toDouble(), // REAL-TIME
        spO2: _spo2 > 0 ? _spo2.toDouble() : 98.0, // REAL-TIME if valid
        temperature: 37.0,     // Constant
        respiratoryRate: 16.0, // Constant
        bloodGlucose: 90.0,    // Constant
        hemoglobin: 12.0,      // Constant
        bodyWeight: 70.0,      // Constant
        fetalHeartRate: 140.0, // Constant
        urineProtein: 0.0,     // Constant
      );
      final result = _mlService.analyzeVitals(input);
      _mlRiskScore = result.riskScore.clamp(0.0, 100.0);
      _mlRiskLabel = result.riskLevelLabel;

      if (result.riskScore >= 50.0) {
        final now = DateTime.now();
        final canSend = _lastAlertSentAt == null ||
            now.difference(_lastAlertSentAt!) >= _alertDebounce;
        if (canSend) {
          _lastAlertSentAt = now;
          unawaited(
            MedMeshIntegrationService.instance.sendVitalsSpikeAlert(
              spikeType: 'Elevated Risk from MultiSensor',
              systolicBp: 120,
              diastolicBp: 80,
              heartRate: _bpm.toDouble(),
              riskScore: result.riskScore,
              riskCategory: result.riskLevelLabel,
            ),
          );
          unawaited(
            SupabaseClinicalSyncService.instance.syncVitalsReading(
              VitalsReading(
                id: 'ws_${now.millisecondsSinceEpoch}',
                patientId:
                    LocalAuthService.effectivePatientId ?? 'local_patient',
                recordedByUserId: LocalAuthService.currentUserId,
                gestationalWeek: input.gestationalWeek,
                systolicBp: input.systolicBp,
                diastolicBp: input.diastolicBp,
                heartRate: input.heartRate,
                spO2: input.spO2,
                temperature: input.temperature,
                respiratoryRate: input.respiratoryRate,
                bloodGlucose: input.bloodGlucose,
                hemoglobin: input.hemoglobin,
                bodyWeight: input.bodyWeight,
                fetalHeartRate: input.fetalHeartRate,
                urineProtein: input.urineProtein,
                riskScore: result.riskScore,
                rawMse: result.rawMse,
                isAnomaly: result.isAnomaly,
                severity: result.severity,
                source: 'esp32_ws',
                recordedAt: now.toUtc(),
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("ML Inference Error: ");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _channel?.sink.close();
    super.dispose();
  }

  void _connectToEsp32() {
    try {
      setState(() {
        _status = "Connecting to ws://192.168.4.1:81...";
      });

      final uri = Uri.parse('ws://192.168.4.1:81');
      _channel = WebSocketChannel.connect(uri);

      _subscription = _channel!.stream.listen(
        (data) {
          String rawString = data.toString().trim();

          if (rawString.contains(',')) {
            List<String> values = rawString.split(',');
            if (values.length >= 7) {
              int? parsedPressure = int.tryParse(values[0]);
              int? parsedBpm = int.tryParse(values[1]);
              int? parsedSpo2 = int.tryParse(values[2]);
              double? parsedX = double.tryParse(values[3]);
              double? parsedY = double.tryParse(values[4]);
              double? parsedZ = double.tryParse(values[5]);
              int? parsedEcg = int.tryParse(values[6]);

              if (parsedPressure != null) {
                setState(() {
                  _currentPressure = parsedPressure;
                  _bpm = parsedBpm ?? 0;
                  _spo2 = parsedSpo2 ?? 0;
                  _accelX = parsedX ?? 0.0;
                  _accelY = parsedY ?? 0.0;
                  _accelZ = parsedZ ?? 0.0;
                  _ecgRaw = parsedEcg ?? 0;

                  // Maintain rolling window of 50 ECG data points for live graph
                  _ecgIndex++;
                  _ecgPoints.add(FlSpot(_ecgIndex.toDouble(), _ecgRaw.toDouble()));
                  if (_ecgPoints.length > 50) {
                    _ecgPoints.removeAt(0);
                  }

                  _isConnected = true;
                  _status = "Connected over Wi-Fi Hotspot!";
                  _runMLAnomalyDetection();
                });
              }
            }
          }
        },
        onError: (error) {
          setState(() {
            _isConnected = false;
            _status = "Connection Failed. Is phone on ESP32-Heatmap Wi-Fi?";
          });
        },
        onDone: () {
          setState(() {
            _isConnected = false;
            _status = "Disconnected from ESP32.";
          });
        },
      );
    } catch (e) {
      setState(() {
        _isConnected = false;
        _status = "Error: $e";
      });
    }
  }

  void _disconnect() {
    _subscription?.cancel();
    _channel?.sink.close();
    setState(() {
      _isConnected = false;
      _status = "Disconnected.";
    });
  }

  Color _getHeatmapColor(double intensity) {
    if (intensity < 0.2) {
      return Color.lerp(
          const Color(0xFF4CAF50), const Color(0xFF8BC34A), intensity / 0.2)!;
    } else if (intensity < 0.4) {
      return Color.lerp(const Color(0xFF8BC34A), const Color(0xFFFFEB3B),
          (intensity - 0.2) / 0.2)!;
    } else if (intensity < 0.7) {
      return Color.lerp(const Color(0xFFFFEB3B), const Color(0xFFFF5722),
          (intensity - 0.4) / 0.3)!;
    } else {
      return Color.lerp(const Color(0xFFFF5722), const Color(0xFFD32F2F),
          (intensity - 0.7) / 0.3)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    double rawNormalized = (_currentPressure / 250.0).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 Health & Motion Monitor'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _isConnected ? Colors.redAccent : Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: _isConnected ? _disconnect : _connectToEsp32,
              icon: Icon(_isConnected ? Icons.wifi_off : Icons.wifi),
              label: Text(_isConnected ? "Disconnect" : "Connect via Wi-Fi"),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CameraPpgScreen()),
                );
              },
              icon: const Icon(Icons.camera_alt_outlined, color: Colors.redAccent),
              label: const Text('No ESP32? Scan with Phone Camera'),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.monitor_heart_outlined, size: 16),
                  label: const Text('Cuffless PTT BP'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CufflessPttScreen()),
                    );
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.emergency_outlined,
                      size: 16, color: Colors.red),
                  label: const Text('Pre-Crash PPH Shock'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PphShockMonitorScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                _status,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _isConnected ? Colors.greenAccent : Colors.amberAccent,
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (_mlReady)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Card(
                  color: Colors.grey[900],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: _mlRiskScore >= 50.0 ? Colors.redAccent : Colors.tealAccent,
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: _mlRiskScore >= 50.0 ? Colors.redAccent : Colors.tealAccent,
                            ),
                            const SizedBox(width: 8),
                            
                          ],
                        ),
                        const SizedBox(height: 16),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                value: _mlRiskScore <= 0.0
                                    ? 0.05
                                    : (_mlRiskScore / 100.0).clamp(0.05, 1.0),
                                strokeWidth: 10,
                                backgroundColor: Colors.grey[800],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _mlRiskScore >= 50.0 ? Colors.redAccent : Colors.tealAccent,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_mlRiskScore.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const Text(
                                  'Risk',
                                  style: TextStyle(color: Colors.white54, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: (_mlRiskScore >= 50.0 ? Colors.redAccent : Colors.tealAccent).withAlpha(30),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _mlRiskLabel.toUpperCase(),
                            style: TextStyle(
                              color: _mlRiskScore >= 50.0 ? Colors.redAccent : Colors.tealAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Heart Rate & SpO2 Dashboard Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      color: Colors.grey[900],
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            const Icon(Icons.favorite,
                                color: Colors.redAccent, size: 28),
                            const SizedBox(height: 4),
                            Text(
                              _bpm > 0 ? '$_bpm BPM' : '-- BPM',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const Text('Heart Rate',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Card(
                      color: Colors.grey[900],
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            const Icon(Icons.water_drop,
                                color: Colors.blueAccent, size: 28),
                            const SizedBox(height: 4),
                            Text(
                              _spo2 > 0 ? '$_spo2%' : '-- %',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const Text('SpO2 Level',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // AD8232 ECG Real-Time Graph
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'AD8232 ECG Waveform',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Raw: $_ecgRaw / 4095',
                            style: const TextStyle(
                                color: Colors.greenAccent, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 120,
                        child: _ecgPoints.isEmpty
                            ? const Center(child: Text("Waiting for ECG stream..."))
                            : LineChart(
                                LineChartData(
                                  gridData: const FlGridData(show: false),
                                  titlesData: const FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minY: 0,
                                  maxY: 4095,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: _ecgPoints,
                                      isCurved: true,
                                      color: Colors.redAccent,
                                      barWidth: 2,
                                      isStrokeCapRound: true,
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
            ),

            // MPU6050 Motion Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      const Icon(Icons.screen_rotation,
                          color: Colors.purpleAccent, size: 28),
                      Text('X: ${_accelX.toStringAsFixed(1)} m/s²',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Y: ${_accelY.toStringAsFixed(1)} m/s²',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Z: ${_accelZ.toStringAsFixed(1)} m/s²',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'Raw Pressure: $_currentPressure / 250',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // 20x20 Heatmap Grid Matrix
            SizedBox(
              height: 350,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 20,
                      crossAxisSpacing: 1.0,
                      mainAxisSpacing: 1.0,
                    ),
                    itemCount: 400,
                    itemBuilder: (context, index) {
                      int row = index ~/ 20;
                      int col = index % 20;

                      double dx = (col - 9.5) / 10.0;
                      double dy = (row - 9.5) / 10.0;
                      double distance = math.sqrt(dx * dx + dy * dy);

                      double patternModifier = 0.85 +
                          0.15 * math.sin(row * 0.8) * math.cos(col * 0.8);

                      double heatRadius = rawNormalized * 1.5;
                      double cellIntensity = 0.0;

                      if (heatRadius > 0.02) {
                        cellIntensity =
                            (1.0 - (distance / heatRadius)).clamp(0.0, 1.0) *
                                rawNormalized *
                                patternModifier;
                      }

                      return Container(
                        decoration: BoxDecoration(
                          color: _getHeatmapColor(cellIntensity),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}