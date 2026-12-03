import os

file_path = 'lib/features/monitoring/presentation/screens/vitals_monitoring_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add MLService imports
if 'features/vitals_anomaly/ml_service.dart' not in content:
    content = content.replace(
        "import 'package:fl_chart/fl_chart.dart';",
        "import 'package:fl_chart/fl_chart.dart';\nimport 'package:chiguru_app_interface/features/vitals_anomaly/ml_service.dart';\nimport 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';"
    )

# 2. Add state variables for ML
if 'MLService _mlService' not in content:
    content = content.replace(
        "  String _status = \"Connect phone to 'ESP32-Heatmap' Wi-Fi first.\";",
        '''  String _status = "Connect phone to 'ESP32-Heatmap' Wi-Fi first.";

  // ===== ML INTEGRATION =====
  final MLService _mlService = MLService();
  bool _mlReady = false;
  double _mlRiskScore = 0.0;
  String _mlRiskLabel = "Initializing...";'''
    )

# 3. Add initState for ML
if 'void initState()' not in content:
    content = content.replace(
        "  @override\n  void dispose() {",
        '''  @override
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
      _mlRiskScore = result.riskScore;
      _mlRiskLabel = result.riskLevelLabel;
      
      if (result.riskScore > 0.5) {
         MedMeshIntegrationService.instance.sendVitalsSpikeAlert(
           spikeType: 'Elevated Risk from MultiSensor',
           systolicBp: 120,
           diastolicBp: 80,
           heartRate: _bpm.toDouble(),
           riskScore: result.riskScore,
           riskCategory: result.riskLevelLabel,
         );
      }
    } catch (e) {
      debugPrint("ML Inference Error: ");
    }
  }

  @override
  void dispose() {'''
    )

# 4. Trigger ML evaluation on websocket update
content = content.replace(
    '''                  _isConnected = true;
                  _status = "Connected over Wi-Fi Hotspot!";
                });''',
    '''                  _isConnected = true;
                  _status = "Connected over Wi-Fi Hotspot!";
                  _runMLAnomalyDetection();
                });'''
)

# 5. Add ML UI Card
content = content.replace(
    '''            // Heart Rate & SpO2 Dashboard Cards''',
    '''            if (_mlReady)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _mlRiskScore > 0.5 ? Colors.redAccent.withAlpha(25) : Colors.tealAccent.withAlpha(25),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _mlRiskScore > 0.5 ? Colors.redAccent.withAlpha(75) : Colors.tealAccent.withAlpha(75)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("AI Anomaly Risk:", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                      Text(
                        '% - ',
                        style: TextStyle(
                          color: _mlRiskScore > 0.5 ? Colors.redAccent : Colors.tealAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Heart Rate & SpO2 Dashboard Cards'''
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated MultiSensorScreen with ML integration.")
