import 'package:chiguru_app_interface/core/platform/list_reshape.dart';
import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/features/doppler_nst/presentation/screens/doppler_nst_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChiguruAnomalyAgent extends StatefulWidget {
  const ChiguruAnomalyAgent({super.key});

  @override
  State<ChiguruAnomalyAgent> createState() => _ChiguruAnomalyAgentState();
}

class _ChiguruAnomalyAgentState extends State<ChiguruAnomalyAgent> {
  final TfliteBridge _bridge = TfliteBridge();
  bool _isModelLoaded = false;
  bool _isLoadingAI = false;
  bool _isLiveMode = false;

  String _predictionResult = "Waiting for Input...";
  String _aiDescription = "Run analysis to generate a clinical summary.";
  Color _statusColor = Colors.grey;

  // Controllers for manual input
  final TextEditingController _fhrController = TextEditingController();
  final TextEditingController _astvController = TextEditingController();
  final TextEditingController _mstvController = TextEditingController();
  final TextEditingController _varController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  // 1. Load the TFLite Edge AI Model
  Future<void> _loadModel() async {
    if (!TfliteBridge.isSupported) return;
    try {
      await _bridge.loadFromAsset('assets/ml/fetal_agent.tflite');
      if (mounted) setState(() => _isModelLoaded = true);
    } catch (e) {
      debugPrint("Error loading TFLite: $e");
    }
  }

  // 2. Fetch Clinical Description from Gemini
  Future<void> _fetchAIDescription(
    String status,
    double fhr,
    double astv,
  ) async {
    setState(() => _isLoadingAI = true);
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      final modelName = dotenv.env['GEMINI_MODEL'] ?? 'gemini-flash-latest';

      if (apiKey == null) throw Exception("API Key Missing");

      final model = GenerativeModel(model: modelName, apiKey: apiKey);

      final prompt =
          "Role: Medical Assistant for Chiguru Maternal Care. "
          "Context: Fetal Heart Health classified as $status. "
          "Data: Baseline FHR $fhr BPM, Abnormal Short Term Variability $astv%. "
          "Task: Provide a 5-line clinical summary explaining the risks and immediate next steps.";

      final response = await model.generateContent([Content.text(prompt)]);
      setState(() {
        _aiDescription = response.text ?? "No summary available.";
        _isLoadingAI = false;
      });
    } catch (e) {
      setState(() {
        _aiDescription =
            "Cloud AI analysis unavailable. Check .env configuration.";
        _isLoadingAI = false;
      });
    }
  }

  // 3. Main Prediction & Validation Logic
  void _predict() {
    if (!_isModelLoaded) return;

    // Simulate Live Data (0 if sensor off) or parse manual
    double fhr = _isLiveMode
        ? 0.0
        : (double.tryParse(_fhrController.text) ?? 0.0);
    double astv = _isLiveMode
        ? 0.0
        : (double.tryParse(_astvController.text) ?? 0.0);
    double mstv = _isLiveMode
        ? 0.0
        : (double.tryParse(_mstvController.text) ?? 0.0);
    double variance = _isLiveMode
        ? 0.0
        : (double.tryParse(_varController.text) ?? 0.0);

    // THRESHOLD: Check for unrealistic data or sensor disconnection
    if (fhr < 50 || fhr > 250 || astv > 100 || (fhr == 0 && _isLiveMode)) {
      setState(() {
        _predictionResult = "Invalid Input";
        _statusColor = Colors.black;
        _aiDescription =
            "Error: Input values ($fhr BPM) are outside realistic physiological limits. Please check sensor connection.";
      });
      return;
    }

    // Prepare TFLite Tensors
    final input = [
      [fhr, astv, mstv, variance],
    ];
    final output = create2dDoubleBuffer(1, 3);

    _bridge.run(input, output);

    // Get Result Class
    List<double> probs = output[0];
    int resIndex = probs.indexOf(probs.reduce((a, b) => a > b ? a : b));

    List<String> labels = ["NORMAL", "SUSPECT", "PATHOLOGIC"];
    List<Color> colors = [Colors.green, Colors.orange, Colors.red];

    setState(() {
      _predictionResult =
          "${labels[resIndex]} (${(probs[resIndex] * 100).toStringAsFixed(1)}%)";
      _statusColor = colors[resIndex];
    });

    // Get Gemini Interpretation
    _fetchAIDescription(labels[resIndex], fhr, astv);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Chiguru Anomaly Agent"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildStatusCard(),
            const SizedBox(height: 20),

            SwitchListTile(
              title: const Text("Live Sensor Mode"),
              subtitle: Text(
                _isLiveMode ? "Awaiting ECG/PPG Stream" : "Manual Input Mode",
              ),
              value: _isLiveMode,
              onChanged: (v) => setState(() => _isLiveMode = v),
            ),

            if (!_isLiveMode) ...[
              _buildInput(_fhrController, "Baseline FHR", Icons.favorite),
              _buildInput(_astvController, "ASTV %", Icons.shutter_speed),
              _buildInput(_mstvController, "MSTV", Icons.analytics),
              _buildInput(_varController, "Variance", Icons.ssid_chart),
            ],

            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: _predict,
              icon: const Icon(Icons.security),
              label: const Text("RUN ANALYSIS"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.blueGrey[800],
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DopplerNstScreen()),
                );
              },
              icon: const Icon(Icons.graphic_eq_rounded, color: Colors.pink),
              label: const Text("Open Acoustic Doppler 20-Min NST Strip"),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),

            const SizedBox(height: 20),
            _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isModelLoaded ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _isModelLoaded ? Colors.green : Colors.red),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isModelLoaded ? Icons.verified_user : Icons.gpp_bad,
            color: _isModelLoaded ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 10),
          Text(
            _isModelLoaded
                ? "Agent Online: Edge AI Active"
                : "Agent Offline: Model Missing",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _isModelLoaded ? Colors.green[800] : Colors.red[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              _predictionResult,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: _statusColor,
              ),
            ),
            const Divider(height: 30),
            const Text(
              "Clinical AI Summary",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 10),
            _isLoadingAI
                ? const CircularProgressIndicator()
                : Text(
                    _aiDescription,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bridge.close();
    super.dispose();
  }
}
