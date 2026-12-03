import 'dart:typed_data';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/services/postnatal_vision_screener_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class PostnatalVisionScreenerScreen extends StatefulWidget {
  const PostnatalVisionScreenerScreen({super.key});

  @override
  State<PostnatalVisionScreenerScreen> createState() =>
      _PostnatalVisionScreenerScreenState();
}

class _PostnatalVisionScreenerScreenState
    extends State<PostnatalVisionScreenerScreen> {
  final ImagePicker _picker = ImagePicker();
  PostnatalScreeningType _mode = PostnatalScreeningType.neonatalJaundice;
  JaundiceZone _kramerZone = JaundiceZone.faceChest;
  Uint8List? _imageBytes;
  PostnatalVisionScreening? _result;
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
        SnackBar(content: Text('Capture unavailable ($e). Try demo.')),
      );
    }
  }

  Future<void> _runDemo({required bool urgent}) async {
    final canvas = img.Image(width: 160, height: 160);
    final int r;
    final int g;
    final int b;
    if (_mode == PostnatalScreeningType.neonatalJaundice) {
      r = urgent ? 236 : 228;
      g = urgent ? 212 : 186;
      b = urgent ? 58 : 148;
      _kramerZone =
          urgent ? JaundiceZone.palmsSolesCritical : JaundiceZone.faceChest;
    } else {
      r = urgent ? 216 : 205;
      g = urgent ? 198 : 158;
      b = urgent ? 76 : 142;
    }

    for (int y = 0; y < 160; y++) {
      for (int x = 0; x < 160; x++) {
        if (x >= 112 && y <= 28) {
          canvas.setPixelRgb(x, y, 248, 248, 246);
        } else {
          canvas.setPixelRgb(x, y, r, g, b);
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

    final res = await PostnatalVisionScreenerService.instance.screenBytes(
      imageBytes: bytes,
      screeningType: _mode,
      kramerZoneOverride: _mode == PostnatalScreeningType.neonatalJaundice
          ? _kramerZone
          : null,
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
    await PostnatalVisionScreenerService.instance.saveAndSync(r);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          r.urgentReferralRequired
              ? 'Urgent postnatal referral alert sent to Doctor!'
              : 'Postnatal vision screening synced to Doctor.',
        ),
        backgroundColor: r.urgentReferralRequired
            ? Colors.red.shade700
            : AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;
    final statusColor = res?.urgentReferralRequired == true
        ? Colors.red.shade700
        : AppColors.tealAccent;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Postnatal Vision Screener'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            SegmentedButton<PostnatalScreeningType>(
              segments: const [
                ButtonSegment(
                  value: PostnatalScreeningType.neonatalJaundice,
                  label: Text('Newborn Jaundice'),
                  icon: Icon(Icons.child_care_rounded),
                ),
                ButtonSegment(
                  value: PostnatalScreeningType.csectionIncision,
                  label: Text('C-Section Incision'),
                  icon: Icon(Icons.healing_rounded),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) {
                setState(() {
                  _mode = s.first;
                  _result = null;
                });
              },
            ),
            if (_mode == PostnatalScreeningType.neonatalJaundice) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<JaundiceZone>(
                initialValue: _kramerZone,
                decoration: const InputDecoration(
                  labelText: 'Kramer Dermal Zone Examined',
                  border: OutlineInputBorder(),
                ),
                items: JaundiceZone.values
                    .map(
                      (z) => DropdownMenuItem(
                        value: z,
                        child: Text(z.displayLabel),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _kramerZone = v);
                },
              ),
            ],
            const SizedBox(height: 14),
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(16),
                image: _imageBytes != null
                    ? DecorationImage(
                        image: MemoryImage(_imageBytes!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: Center(
                child: Text(
                  _mode == PostnatalScreeningType.neonatalJaundice
                      ? 'Align Newborn Forehead / Sternum / Palm'
                      : 'Align C-Section Surgical Incision',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                  ),
                ),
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
                    label: const Text('Capture'),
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
                  label: const Text('Demo: Normal'),
                  onPressed: () => _runDemo(urgent: false),
                ),
                ActionChip(
                  label: Text(
                    _mode == PostnatalScreeningType.neonatalJaundice
                        ? 'Demo: Critical Icterus (>=15 mg/dL)'
                        : 'Demo: Purulent Exudate',
                  ),
                  onPressed: () => _runDemo(urgent: true),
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
                  side: BorderSide(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (res.screeningType ==
                          PostnatalScreeningType.neonatalJaundice) ...[
                        Text(
                          '${res.bilirubinMgDl?.toStringAsFixed(1) ?? '--'} mg/dL Bilirubin Est.',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Zone: ${res.jaundiceZone.displayLabel}'),
                        const SizedBox(height: 6),
                        Text(
                          res.urgentReferralRequired
                              ? 'URGENT: Bilirubin >= 15 mg/dL or palms/soles icterus. Immediate NICU phototherapy referral.'
                              : 'Monitor feeding & repeat dermal check in 12 hours.',
                        ),
                      ] else ...[
                        Text(
                          res.woundStatus.displayLabel,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          res.urgentReferralRequired
                              ? 'URGENT: Signs of surgical site infection / dehiscence. Refer for OBGYN wound review.'
                              : 'Clean healing appearance. Keep incision dry and clean.',
                        ),
                      ],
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
                  backgroundColor: statusColor,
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
