import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Crisp medical disclaimer footer rendered on every AI clinical screen.
class ClinicalDecisionSupportBanner extends StatelessWidget {
  const ClinicalDecisionSupportBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: ChiguruTheme.surfaceLight,
          border: Border(
            top: BorderSide(color: ChiguruTheme.borderLight),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: ChiguruClay.insetWellDecoration(
                context,
                radius: 8,
                tint: ChiguruTheme.emeraldPrimary,
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: ChiguruTheme.emeraldPrimary,
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'Clinical Decision Support — Not an Independent Medical Diagnosis',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: ChiguruTheme.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
