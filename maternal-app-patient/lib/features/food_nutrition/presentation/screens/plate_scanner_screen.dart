import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/food_nutrition/theme/app_theme.dart';
import 'package:chiguru_app_interface/features/food_nutrition/data/repositories/plate_analysis_repository.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/plate_nutrients.dart';
import 'package:chiguru_app_interface/features/food_nutrition/widgets/glass_card.dart';
import 'package:chiguru_app_interface/features/food_nutrition/presentation/widgets/bounding_box_painter.dart';

class PlateScannerScreen extends StatefulWidget {
  final bool runSamplePlate;
  final Function(PlateNutrients nutrients)? onPlateLogged;

  const PlateScannerScreen({
    super.key,
    this.runSamplePlate = false,
    this.onPlateLogged,
  });

  @override
  State<PlateScannerScreen> createState() => _PlateScannerScreenState();
}

class _PlateScannerScreenState extends State<PlateScannerScreen> {
  final PlateAnalysisRepository _repository = PlateAnalysisRepository();

  CameraController? _cameraController;
  bool _isInit = false;
  bool _isAnalyzing = false;
  String _statusText = "Initializing edge-AI models...";

  PlateNutrients? _results;
  ui.Image? _analyzedImage;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await _repository.init();

      if (widget.runSamplePlate) {
        setState(() {
          _isInit = true;
          _statusText = "Ready to analyze sample plate";
        });
        _analyzeSamplePlate();
      } else {
        _initCamera();
      }
    } catch (e) {
      setState(() {
        _isInit = true;
        _statusText = "Initialization failed: $e";
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception("No cameras available on device.");
      }

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      setState(() {
        _isInit = true;
        _statusText = "Align plate inside camera frame";
      });
    } catch (e) {
      setState(() {
        _isInit = true;
        _statusText = "Camera unavailable: ${e.toString().split('\n').first}";
      });
    }
  }

  Future<void> _analyzeSamplePlate() async {
    setState(() {
      _isAnalyzing = true;
      _statusText = "Preprocessing sample image...";
    });

    try {
      final pixels = await _getPixelsFromAsset('assets/sample_plate.jpg');

      setState(() {
        _statusText = "Running TFLite float16 inference (38ms)...";
      });

      final nutrients = await _repository.analyzePlate(pixels);

      final data = await DefaultAssetBundle.of(context).load('assets/sample_plate.jpg');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final fi = await codec.getNextFrame();

      setState(() {
        _results = nutrients;
        _analyzedImage = fi.image;
        _isAnalyzing = false;
        _statusText = "Analysis Complete";
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _statusText = "Analysis failed: $e";
      });
    }
  }

  Future<void> _analyzeCameraFrame() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    setState(() {
      _isAnalyzing = true;
      _statusText = "Capturing plate frame...";
    });

    try {
      final XFile file = await _cameraController!.takePicture();

      setState(() {
        _statusText = "Preprocessing camera frame...";
      });

      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final fi = await codec.getNextFrame();

      final pixels = await _getPixelsFromImage(fi.image);

      setState(() {
        _statusText = "Running TFLite inference...";
      });

      final nutrients = await _repository.analyzePlate(pixels);

      setState(() {
        _results = nutrients;
        _analyzedImage = fi.image;
        _isAnalyzing = false;
        _statusText = "Analysis Complete";
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _statusText = "Frame analysis failed: $e";
      });
    }
  }

  Future<List<double>> _getPixelsFromAsset(String assetPath) async {
    final data = await DefaultAssetBundle.of(context).load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final fi = await codec.getNextFrame();
    return _getPixelsFromImage(fi.image);
  }

  Future<List<double>> _getPixelsFromImage(ui.Image image) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 320, 320));

    paintImage(
      canvas: canvas,
      rect: const Rect.fromLTWH(0, 0, 320, 320),
      image: image,
      fit: BoxFit.fill,
    );

    final picture = recorder.endRecording();
    final resized = await picture.toImage(320, 320);
    final byteData = await resized.toByteData(format: ui.ImageByteFormat.rawRgba);

    if (byteData == null) throw Exception("Failed to read image byte buffer.");

    final rgba = byteData.buffer.asUint8List();
    final List<double> normalized = [];

    for (int i = 0; i < rgba.length; i += 4) {
      normalized.add(rgba[i] / 255.0);
      normalized.add(rgba[i + 1] / 255.0);
      normalized.add(rgba[i + 2] / 255.0);
    }

    return normalized;
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Plate Scanner & Diagnostics"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: !_isInit
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top status bar
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.black.withOpacity(0.3),
                  child: Row(
                    children: [
                      Icon(
                        _isAnalyzing ? Icons.sync : Icons.check_circle_outline,
                        color: _isAnalyzing ? AppTheme.accentCarbs : Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusText,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

                // Viewport Box
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderBg),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_results != null && _analyzedImage != null)
                          CustomPaint(
                            painter: BoundingBoxPainter(
                              image: _analyzedImage!,
                              detections: _results!.breakdown,
                            ),
                          )
                        else if (!widget.runSamplePlate &&
                            _cameraController != null &&
                            _cameraController!.value.isInitialized)
                          CameraPreview(_cameraController!)
                        else
                          const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.restaurant, size: 64, color: Colors.white24),
                                SizedBox(height: 16),
                                Text(
                                  "Preparing camera viewport...",
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ],
                            ),
                          ),
                        if (_isAnalyzing)
                          Container(
                            color: Colors.black54,
                            alignment: Alignment.center,
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text(
                                  "Executing Edge AI Diagnostics...",
                                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Output Macros Card
                if (_results != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            "PLATE CONSTITUENTS",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Colors.white54,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._results!.breakdown.map((item) {
                            final bool wasFallback = item['detected_class'] != item['final_class'];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "${item['detected_class']}",
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      if (wasFallback) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.accentFat.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: AppTheme.accentFat.withOpacity(0.5)),
                                          ),
                                          child: const Text(
                                            "FALLBACK",
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.accentFat,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    "${(item['weight_g'] as double).toInt()}g (${((item['confidence'] as double) * 100).toInt()}% conf)",
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const Divider(color: AppTheme.borderBg, height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildNutrientStat("Carbs", "${_results!.totalCarbs.toInt()}g", AppTheme.accentCarbs),
                              _buildNutrientStat("Protein", "${_results!.totalProtein.toInt()}g", AppTheme.accentProtein),
                              _buildNutrientStat("Fat", "${_results!.totalFat.toInt()}g", AppTheme.accentFat),
                              _buildNutrientStat(
                                "Calories",
                                "${_results!.totalCalories.toInt()} kcal",
                                AppTheme.accentCalories,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              widget.onPlateLogged?.call(_results!);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Macronutrients successfully logged to Dashboard!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            child: const Text("Log Plate to Dashboard"),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_results == null &&
                    !widget.runSamplePlate &&
                    _cameraController != null &&
                    _cameraController!.value.isInitialized)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _analyzeCameraFrame,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: Colors.deepPurple,
                      ),
                      child: const Text("Analyze Food Plate"),
                    ),
                  ),
                const SizedBox(height: 30),
              ],
            ),
    );
  }

  Widget _buildNutrientStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ],
    );
  }
}
