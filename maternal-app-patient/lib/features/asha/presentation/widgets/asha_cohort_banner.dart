import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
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

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: hasTarget ? AppColors.tealLight : AppColors.roseLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasTarget
                  ? AppColors.tealAccent.withValues(alpha: 0.4)
                  : AppColors.roseAccent.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.supervisor_account_rounded,
                color: hasTarget ? AppColors.tealAccent : AppColors.roseAccent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ASHA Worker Mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      hasTarget
                          ? 'Acting for: $motherName'
                          : 'No mother selected in cohort',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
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
                child: Text(hasTarget ? 'Switch' : 'Select'),
              ),
            ],
          ),
        );
      },
    );
  }
}
