import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../digital_twin_inspector/providers/digital_twin_providers.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/referral_dispatch_providers.dart';
import '../services/referral_handover_service.dart';

Future<void> showReferralHandoverSlipDialog({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final bundle = ref.read(selectedPatientClinicalBundleProvider).valueOrNull;
  final twinData = ref.read(digitalTwinPatientDataProvider).valueOrNull;
  final dispatchItem = ref.read(selectedPatientDispatchItemProvider);
  if (bundle == null || twinData == null || dispatchItem == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Patient dossier still loading; please try again in a moment.'),
      ),
    );
    return;
  }

  final generated = await ref
      .read(referralHandoverServiceProvider)
      .compileAndLog(
        bundle: bundle,
        twinData: twinData,
        dispatchItem: dispatchItem,
      );

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        'Official RCH Referral Handover • ${generated.packet.patientName}',
      ),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ClinicalTheme.bgElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ClinicalTheme.borderSubtle),
            ),
            child: SelectableText(
              generated.markdownSlip,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: generated.markdownSlip));
            if (ctx.mounted) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(content: Text('Referral slip copied to clipboard.')),
              );
            }
          },
          child: const Text('Copy Slip'),
        ),
        OutlinedButton(
          onPressed: () async {
            final path = await ReferralHandoverService.saveSlipFile(
              fileName: '${generated.packet.packetId}.html',
              content: generated.htmlSlip,
            );
            if (ctx.mounted) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(
                    path != null
                        ? 'Saved print-ready HTML to $path'
                        : 'Unable to write file on this platform.',
                  ),
                ),
              );
            }
          },
          child: const Text('Save Print-Ready HTML'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}
