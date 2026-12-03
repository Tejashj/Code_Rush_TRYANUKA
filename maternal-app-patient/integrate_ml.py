import json

file_path = 'lib/features/monitoring/presentation/screens/vitals_monitoring_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()
    
# Chunk 1
content = content.replace(
'''import 'package:chiguru_app_interface/core/services/local_auth_service.dart';''',
'''import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/ml_service.dart';'''
)

# Chunk 2
content = content.replace(
'''  // ===== STATE SYSTEM =====
  String status = "DETECTING";
  String recommendation = "";
  Color statusColor = Colors.grey;
  
  bool isSaving = false;
  int offlineCount = 0;''',
'''  // ===== STATE SYSTEM =====
  String status = "DETECTING";
  String recommendation = "";
  Color statusColor = Colors.grey;
  
  bool isSaving = false;
  int offlineCount = 0;

  // ===== ML INTEGRATION =====
  final MLService _mlService = MLService();
  bool _mlReady = false;
  double _mlRiskScore = 0.0;
  String _mlRiskLabel = "Initializing...";'''
)

# Chunk 3
content = content.replace(
'''  @override
  void initState() {
    super.initState();
    _loadOfflineCount();
  }''',
'''  @override
  void initState() {
    super.initState();
    _loadOfflineCount();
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
  }'''
)

# Chunk 4
content = content.replace(
'''      MedMeshIntegrationService.instance.sendVitalsSpikeAlert(
        spikeType: 'Dangerous Heart Rate Spike ( bpm)',
        systolicBp: 140,
        diastolicBp: 90,
        heartRate: bpm,
        riskScore: 0.95,
        riskCategory: 'CRITICAL ECG HEART RATE SPIKE',
      );
    }
  }''',
'''      MedMeshIntegrationService.instance.sendVitalsSpikeAlert(
        spikeType: 'Dangerous Heart Rate Spike ( bpm)',
        systolicBp: 140,
        diastolicBp: 90,
        heartRate: bpm,
        riskScore: 0.95,
        riskCategory: 'CRITICAL ECG HEART RATE SPIKE',
      );
    }

    if (_mlReady) {
      _runMLAnomalyDetection();
    }
  }

  void _runMLAnomalyDetection() {
    try {
      final input = VitalsInput(
        gestationalWeek: 28.0, // Constant
        systolicBp: 120.0,     // Constant
        diastolicBp: 80.0,     // Constant
        heartRate: bpm,        // REAL-TIME SENSOR DATA
        spO2: 98.0,            // Constant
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
    } catch (e) {
      debugPrint("ML Inference Error: ");
    }
  }'''
)

# Chunk 5
content = content.replace(
'''              child: Text(recommendation, 
                textAlign: TextAlign.center,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Align(alignment: Alignment.centerLeft, child: Text("FOETAL MONITORING", style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.2))),
            ),''',
'''              child: Text(recommendation, 
                textAlign: TextAlign.center,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
            ),

            if (_mlReady)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.symmetric(horizontal: 10),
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

            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Align(alignment: Alignment.centerLeft, child: Text("FOETAL MONITORING", style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.2))),
            ),'''
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated vitals_monitoring_screen.dart with ML integration.")
