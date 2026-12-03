import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Persistent banner shown to logged-in ASHA / Middle Health Workers so they
/// always see which mother they are logging clinical data for and can switch
/// mothers in one tap.
class AshaCohortBanner extends StatelessWidget {
  const AshaCohortBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!LocalAuthService.isAshaWorker) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<String?>(
      valueListenable: LocalAuthService.activePatientNotifier,
      builder: (context, _, __) {
        final motherName = LocalAuthService.activePatientName;
        final hasTarget = LocalAuthService.hasSelectedCohortPatient;
        final accent = hasTarget
            ? ChiguruTheme.emeraldPrimary
            : ChiguruTheme.terracottaAccent;

        return ChiguruClayCard(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          radius: 20,
          tint: accent,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: ChiguruClay.insetWellDecoration(
                  context,
                  radius: 12,
                  tint: accent,
                ),
                child: Icon(
                  Icons.supervisor_account_rounded,
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ASHA Worker Mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      hasTarget
                          ? 'Acting for: $motherName'
                          : 'No mother selected in cohort',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AshaCohortScreen(popOnSelect: true),
                    ),
                  );
                },
                child: Text(
                  hasTarget ? 'Switch' : 'Select',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
