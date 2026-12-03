import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/extensions/chiguru_shared_extensions.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/kick_contraction_providers.dart';

class KickContractionMonitorPanel extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const KickContractionMonitorPanel({super.key, required this.bundle});

  Color _stageColor(LaborStageInference stage) => switch (stage) {
        LaborStageInference.activeLabor => ClinicalTheme.p0Red,
        LaborStageInference.prodromal => ClinicalTheme.p1Amber,
        LaborStageInference.braxtonHicks => ClinicalTheme.p2Yellow,
        LaborStageInference.quiescent => ClinicalTheme.safeGreen,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(selectedPatientKickContractionProvider);
    final dispatchedIds = ref.watch(dispatchedLaborAlertIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading kick/contraction logs: $e'),
        data: (logs) {
          if (logs.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.timer_outlined, color: ClinicalTheme.primaryTeal, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Fetal Kick Velocity & Contraction Monitor',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'No fetal kick or uterine contraction sessions logged yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final log = logs.first;
          final stageColor = _stageColor(log.laborStageInference);
          final isDispatched = dispatchedIds.contains(log.id);
          final intervalMin = (log.avgContractionIntervalSec / 60.0).toStringAsFixed(1);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_rounded, color: stageColor, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Fetal Kick Velocity & Contraction Monitor',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: stageColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: stageColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          log.laborStageInference.displayLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: stageColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: isDispatched
                        ? null
                        : () async {
                            await ref
                                .read(laborRoomAlertDispatcherProvider)
                                .dispatchAmbulanceAndLaborRoom(
                                  log: log,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Ambulance & PHC Labor Room alert dispatched for ${bundle.summary.profile.fullName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isDispatched
                          ? ClinicalTheme.safeGreen
                          : (log.laborStageInference == LaborStageInference.activeLabor ||
                                  log.reducedMovementAlert
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.primaryTeal),
                      foregroundColor: isDispatched ||
                              (log.laborStageInference != LaborStageInference.activeLabor &&
                                  !log.reducedMovementAlert)
                          ? Colors.black
                          : Colors.white,
                    ),
                    icon: Icon(
                      isDispatched
                          ? Icons.verified_rounded
                          : Icons.emergency_share_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isDispatched
                          ? 'Labor Room Alert Dispatched'
                          : 'Dispatch Ambulance / PHC Labor Room Alert',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (log.reducedMovementAlert) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p0Red.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: ClinicalTheme.p0Red.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_rounded, color: ClinicalTheme.p0Red, size: 17),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'REDUCED FETAL MOVEMENT ALERT: Kick velocity below safe threshold (< 10 kicks / 2 hrs). Immediate NST / Doppler review advised.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFD6D9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _KclStatCard(
                    label: 'Fetal Kick Velocity',
                    value: '${log.kicksPerHour.toStringAsFixed(1)} kicks/hr',
                    sub: '${log.fetalKickCount} kicks in ${log.durationMinutes} min',
                    color: log.reducedMovementAlert
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.primaryTeal,
                  ),
                  _KclStatCard(
                    label: 'Contraction Frequency',
                    value: 'Every $intervalMin min',
                    sub: '${log.contractionCount} contractions logged',
                    color: stageColor,
                  ),
                  _KclStatCard(
                    label: 'Contraction Duration',
                    value: '${log.avgContractionDurationSec.round()} sec avg',
                    sub:
                        'Session ${DateFormat('MMM d, HH:mm').format(log.sessionStart.toLocal())}',
                    color: ClinicalTheme.accentBlue,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KclStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;

  const _KclStatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 225,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: ClinicalTheme.textSecondary)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11, color: ClinicalTheme.textMuted)),
        ],
      ),
    );
  }
}
