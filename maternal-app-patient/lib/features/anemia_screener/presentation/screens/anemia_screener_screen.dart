import 'dart:typed_data';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/anemia_screener_service.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/color_calibration_processor.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class AnemiaScreenerScreen extends StatefulWidget {
  const AnemiaScreenerScreen({super.key});

  @override
  State<AnemiaScreenerScreen> createState() => _AnemiaScreenerScreenState();
}

class _AnemiaScreenerScreenState extends State<AnemiaScreenerScreen> {
  final ImagePicker _picker = ImagePicker();
  AnemiaCaptureSite _captureSite = AnemiaCaptureSite.conjunctiva;
  Uint8List? _imageBytes;
  AnemiaScreeningResult? _result;
  CalibratedColorMetrics? _metrics;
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
        SnackBar(content: Text('Capture unavailable ($e). Try gallery or demo.')),
      );
    }
  }

  Future<void> _runCalibratedDemoPatch({required bool severe}) async {
    // Synthesize a calibrated 160x160 PNG with white card top-right + ROI color
    final canvas = img.Image(width: 160, height: 160);
    final r = severe ? 168 : 222;
    final g = severe ? 158 : 124;
    final b = severe ? 154 : 118;
    for (int y = 0; y < 160; y++) {
      for (int x = 0; x < 160; x++) {
        final inWhiteRef = x >= 112 && y <= 28;
        if (inWhiteRef) {
          canvas.setPixelRgb(x, y, 248, 248, 246);
        } else {
          canvas.setPixelRgb(x, y, r, g, b);
        }
      }
    }
    final bytes = Uint8List.fromList(img.encodePng(canvas));
    await _analyzeBytes(bytes);
  }

  Future<void> _analyzeBytes(Uint8List bytes) async {
    setState(() {
      _processing = true;
      _saved = false;
      _imageBytes = bytes;
    });

    final (res, metrics) = await AnemiaScreenerService.instance.screenImageBytes(
      imageBytes: bytes,
      captureSite: _captureSite,
    );

    if (!mounted) return;
    setState(() {
      _result = res;
      _metrics = metrics;
      _processing = false;
    });
  }

  Future<void> _saveAndSync() async {
    final res = _result;
    if (res == null || _saved) return;
    await AnemiaScreenerService.instance.saveAndSync(res);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.anemiaTier == AnemiaTier.severe
              ? 'Severe Anemia (${res.estimatedHbGdl} g/dL) synced & P0 alert sent!'
              : 'Anemia screening (${res.estimatedHbGdl} g/dL) synced to Doctor.',
        ),
        backgroundColor: res.anemiaTier == AnemiaTier.severe
            ? Colors.red.shade700
            : AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final tierColor = switch (result?.anemiaTier) {
      AnemiaTier.severe => Colors.red.shade700,
      AnemiaTier.moderate => Colors.deepOrange,
      AnemiaTier.mild => Colors.amber.shade800,
      _ => AppColors.tealAccent,
    };

    return ChiguruClayScaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Anemia Screener (CV + TFLite)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            ChiguruClayCard(
              radius: 20,
              padding: const EdgeInsets.all(6),
              child: SegmentedButton<AnemiaCaptureSite>(
                segments: const [
                  ButtonSegment(
                    value: AnemiaCaptureSite.conjunctiva,
                    label: Text('Lower Eyelid Conjunctiva'),
                    icon: Icon(Icons.visibility_outlined),
                  ),
                  ButtonSegment(
                    value: AnemiaCaptureSite.nailbed,
                    label: Text('Fingernail Bed'),
                    icon: Icon(Icons.back_hand_outlined),
                  ),
                ],
                selected: {_captureSite},
                onSelectionChanged: (s) {
                  setState(() => _captureSite = s.first);
                  if (_imageBytes != null) _analyzeBytes(_imageBytes!);
                },
              ),
            ),
            const SizedBox(height: 16),
            _buildGuidedViewfinder(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ChiguruClayButton(
                    onPressed:
                        _processing ? null : () => _pickImage(ImageSource.camera),
                    icon: Icons.camera_alt_rounded,
                    label: 'Capture',
                    color: ChiguruTheme.emeraldPrimary,
                    expanded: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _processing ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery / Web'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Demo: Healthy Conjunctiva'),
                  onPressed: () => _runCalibratedDemoPatch(severe: false),
                ),
                ActionChip(
                  label: const Text('Demo: Severe Pallor (<7 g/dL)'),
                  onPressed: () => _runCalibratedDemoPatch(severe: true),
                ),
              ],
            ),
            if (_processing)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (result != null && !_processing) ...[
              const SizedBox(height: 16),
              _buildResultCard(result, tierColor),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _saved ? null : _saveAndSync,
                icon: Icon(
                  _saved ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded,
                ),
                label: Text(_saved ? 'Synced to Doctor' : 'Save & Sync to Doctor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: tierColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGuidedViewfinder() {
    return Container(
      height: 220,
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
              width: 170,
              height: 105,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(56),
                border: Border.all(color: Colors.tealAccent, width: 2.5),
              ),
              child: Center(
                child: Text(
                  _captureSite == AnemiaCaptureSite.conjunctiva
                      ? 'Align Lower Eyelid Here'
                      : 'Align Fingernail Bed Here',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildResultCard(AnemiaScreeningResult result, Color tierColor) {
    final hbProgress = ((result.estimatedHbGdl - 4.0) / 11.0).clamp(0.0, 1.0);
    final advice = switch (result.anemiaTier) {
      AnemiaTier.severe =>
        'URGENT: Hb < 7.0 g/dL. Immediate PHC/District Hospital referral for IV Iron Sucrose / blood transfusion assessment.',
      AnemiaTier.moderate =>
        'Moderate Anemia (7.0–9.9 g/dL). Double IFA dose + IV Iron Sucrose evaluation by consulting physician.',
      AnemiaTier.mild =>
        'Mild Anemia (10.0–10.9 g/dL). Daily Iron-Folic Acid (IFA) + vitamin C rich foods (amla, citrus, jaggery, leafy greens).',
      AnemiaTier.normal =>
        'Normal Maternal Hb (>= 11.0 g/dL). Continue routine prophylactic IFA & balanced iron-rich diet.',
    };

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tierColor.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${result.estimatedHbGdl.toStringAsFixed(1)} g/dL',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: tierColor,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    result.anemiaTier.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: tierColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: hbProgress,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                color: tierColor,
              ),
            ),
            const SizedBox(height: 10),
            if (_metrics != null)
              Text(
                'CIELAB a*: ${_metrics!.aStar.toStringAsFixed(1)} • White-balance calibrated: ${result.whiteBalanceCalibrated ? 'Yes' : 'Auto'} • Conf: ${(result.confidenceScore * 100).toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            const SizedBox(height: 10),
            Text(advice, style: const TextStyle(height: 1.35)),
          ],
        ),
      ),
    );
  }
}
