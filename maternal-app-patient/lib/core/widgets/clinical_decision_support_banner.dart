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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          border: Border(
            top: BorderSide(color: Colors.blueGrey.shade100),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_user_outlined,
              size: 15,
              color: Colors.blueGrey.shade700,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Clinical Decision Support — Not an Independent Medical Diagnosis',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
