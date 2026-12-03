import 'dart:typed_data';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/blood_loss_screener/services/blood_loss_screener_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class BloodLossScreenerScreen extends StatefulWidget {
  const BloodLossScreenerScreen({super.key});

  @override
  State<BloodLossScreenerScreen> createState() =>
      _BloodLossScreenerScreenState();
}

class _BloodLossScreenerScreenState extends State<BloodLossScreenerScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  BloodLossGravimetricLog? _result;
  bool _processing = false;
  bool _saved = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await _analyzeBytes(bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera/gallery unavailable ($e). Try demo.')),
      );
    }
  }

  Future<void> _runDemoPad({required String kind}) async {
    final canvas = img.Image(width: 160, height: 160);
    for (int y = 0; y < 160; y++) {
      for (int x = 0; x < 160; x++) {
        final inWhiteRef = x >= 112 && y <= 28;
        if (inWhiteRef) {
          canvas.setPixelRgb(x, y, 248, 248, 246);
          continue;
        }
        final dx = (x - 80) / 1.1;
        final dy = (y - 80) / 0.85;
        final dist = dx * dx + dy * dy;
        final double radiusSq = kind == 'hemorrhagic'
            ? 3200.0
            : kind == 'septic'
                ? 1800.0
                : 900.0;
        if (dist <= radiusSq) {
          if (kind == 'septic') {
            canvas.setPixelRgb(x, y, 122, 112, 48);
          } else if (kind == 'hemorrhagic') {
            canvas.setPixelRgb(x, y, 148, 16, 20);
          } else {
            canvas.setPixelRgb(x, y, 185, 52, 56);
          }
        } else {
          canvas.setPixelRgb(x, y, 242, 242, 240);
        }
      }
    }
    await _analyzeBytes(Uint8List.fromList(img.encodePng(canvas)));
  }

  Future<void> _analyzeBytes(Uint8List bytes) async {
    setState(() {
      _processing = true;
      _saved = false;
      _imageBytes = bytes;
    });

    final res = await BloodLossScreenerService.instance.screenPadBytes(
      imageBytes: bytes,
    );
    if (!mounted) return;
    setState(() {
      _result = res;
      _processing = false;
    });
  }

  Future<void> _saveAndSync() async {
    final r = _result;
    if (r == null || _saved) return;
    await BloodLossScreenerService.instance.saveAndSync(r);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          r.pphAlertTriggered
              ? 'P0 Hemorrhage / Sepsis alert broadcasted & synced!'
              : 'Pad log (${r.estimatedVolumeMl} mL) synced to Doctor.',
        ),
        backgroundColor:
            r.pphAlertTriggered ? Colors.red.shade700 : AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;
    final cumProgress = ((res?.cumulative24hMl ?? 0.0) / 500.0).clamp(0.0, 1.0);
    final alertColor = res?.pphAlertTriggered == true
        ? Colors.red.shade700
        : AppColors.tealAccent;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Postpartum Blood-Loss Screener'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            // Guided pad + reference-card framing overlay
            Container(
              height: 210,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(18),
                image: _imageBytes != null
                    ? DecorationImage(
                        image: MemoryImage(_imageBytes!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      width: 190,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.pinkAccent, width: 2.5),
                      ),
                      child: const Center(
                        child: Text(
                          'Align Maternity Pad Here',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 82,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Center(
                        child: Text(
                          'White Card',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        _processing ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Capture Pad'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _processing ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery / Web'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Demo: Normal Rubra'),
                  onPressed: () => _runDemoPad(kind: 'rubra'),
                ),
                ActionChip(
                  label: const Text('Demo: Heavy Hemorrhage'),
                  onPressed: () => _runDemoPad(kind: 'hemorrhagic'),
                ),
                ActionChip(
                  label: const Text('Demo: Septic Lochia'),
                  onPressed: () => _runDemoPad(kind: 'septic'),
                ),
              ],
            ),
            if (_processing)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (res != null && !_processing) ...[
              const SizedBox(height: 14),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: alertColor.withValues(alpha: 0.4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${res.estimatedVolumeMl.toStringAsFixed(0)} mL',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: alertColor,
                            ),
                          ),
                          const Spacer(),
                          Chip(
                            label: Text(
                              res.lochiaStage.displayLabel,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                            backgroundColor: alertColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '24h Cumulative: ${res.cumulative24hMl.toStringAsFixed(0)} / 500 mL WHO PPH Threshold',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: cumProgress,
                          minHeight: 10,
                          backgroundColor: Colors.grey.shade200,
                          color: alertColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _saved ? null : _saveAndSync,
                icon: Icon(_saved
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_upload_rounded),
                label: Text(_saved ? 'Synced to Doctor' : 'Save & Sync'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: alertColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
