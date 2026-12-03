import 'package:flutter/material.dart';

/// Subtle mandatory clinical disclaimer badge displayed beneath AI decision
/// support panels inside [PatientInspectorView].
class ClinicalDecisionSupportFooter extends StatelessWidget {
  final String? moduleTag;

  const ClinicalDecisionSupportFooter({super.key, this.moduleTag});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 13,
            color: Colors.amber,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              moduleTag == null
                  ? 'Clinical Decision Support — Physician Verification Required'
                  : '$moduleTag • Clinical Decision Support — Physician Verification Required',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Colors.amber.shade200,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
