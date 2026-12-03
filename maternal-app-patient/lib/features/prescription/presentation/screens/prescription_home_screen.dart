import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/prescription/presentation/screens/prescription_camera_screen.dart';

class PrescriptionHomeScreen extends StatelessWidget {
  const PrescriptionHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChiguruClayScaffold(
      appBar: AppBar(
        title: const Text(
          'Prescription Analysis',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: ChiguruTheme.inkPrimary,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: ChiguruTheme.inkPrimary,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ChiguruClayCard(
                    radius: 28,
                    padding: const EdgeInsets.all(20),
                    tint: ChiguruTheme.emeraldPrimary,
                    child: const Icon(
                      Icons.document_scanner_outlined,
                      size: 64,
                      color: ChiguruTheme.emeraldPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Main Title & Description
                const Text(
                  'Understand Your Medication',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: ChiguruTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Upload a picture of your doctor\'s prescription. Our AI will analyze the handwriting and provide you with clear, easy-to-understand details about your prescribed medications, dosages, and safety guidelines during pregnancy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: ChiguruTheme.inkSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),

                // Informative Steps
                ChiguruClayCard(
                  radius: 24,
                  padding: const EdgeInsets.all(22),
                  tint: ChiguruTheme.emeraldPrimary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInstructionStep(
                        theme,
                        '1',
                        'Snap a clear, well-lit photo of the prescription.',
                      ),
                      const SizedBox(height: 16),
                      _buildInstructionStep(
                        theme,
                        '2',
                        'Wait a moment for the AI to extract the text.',
                      ),
                      const SizedBox(height: 16),
                      _buildInstructionStep(
                        theme,
                        '3',
                        'Review the breakdown and safety information.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Main Action Button
                ChiguruClayButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PrescriptionCameraScreen(),
                      ),
                    );
                  },
                  icon: Icons.camera_alt_outlined,
                  label: 'Scan Prescription',
                  expanded: true,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionStep(ThemeData theme, String step, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step,
              style: TextStyle(
                color: theme.colorScheme.surface,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
