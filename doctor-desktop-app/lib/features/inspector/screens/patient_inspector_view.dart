import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../anemia_queue/widgets/anemia_cohort_queue_panel.dart';
import '../../cohort/providers/cohort_providers.dart';
import '../../digital_twin_inspector/providers/digital_twin_providers.dart';
import '../../digital_twin_inspector/widgets/digital_twin_trajectory_panel.dart';
import '../../digital_twin_inspector/widgets/hr_anomaly_agent_card.dart';
import '../../digital_twin_inspector/widgets/vernacular_voice_triage_feed.dart';
import '../../fetal_womb_twin/widgets/doctor_fetal_womb_twin_panel.dart';
import '../widgets/clinical_decision_support_footer.dart';
import '../../kick_contraction_monitor/widgets/kick_contraction_monitor_panel.dart';
import '../../metabolic_console/widgets/metabolic_glycemic_panel.dart';
import '../../nst_viewer/widgets/remote_nst_strip_panel.dart';
import '../../postnatal_audit/widgets/blood_loss_audit_panel.dart';
import '../../postnatal_audit/widgets/postnatal_vision_triage_panel.dart';
import '../../ppg_inspector/widgets/camera_ppg_inspector_panel.dart';
import '../../pph_console/widgets/pph_compensatory_console_card.dart';
import '../../ptt_inspector/widgets/cuffless_ptt_trend_panel.dart';
import '../../referral_dispatch/widgets/patient_referral_dispatch_card.dart';
import '../../referral_dispatch/widgets/referral_handover_dialog.dart';
import '../../sbar_triage/widgets/sbar_triage_brief_card.dart';
import '../providers/inspector_providers.dart';
import '../widgets/epds_trend_chart.dart';
import '../widgets/prescription_safety_card.dart';
import '../widgets/subjective_preeclampsia_card.dart';
import '../widgets/vitals_telemetry_chart.dart';

class PatientInspectorView extends ConsumerWidget {
  const PatientInspectorView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cohortAsync = ref.watch(cohortRegistryProvider);
    final selectedId = ref.watch(selectedPatientIdProvider);
    final bundleAsync = ref.watch(selectedPatientClinicalBundleProvider);
    final twinAsync = ref.watch(digitalTwinPatientDataProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 960;

    return Row(
      children: [
        // Left pane: Mother selector rail
        if (isWide)
          Container(
            width: 280,
            decoration: const BoxDecoration(
              color: ClinicalTheme.bgSurface,
              border: Border(right: BorderSide(color: ClinicalTheme.borderSubtle)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Text(
                    'Cohort Mothers',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ClinicalTheme.textPrimary,
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: cohortAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('$e')),
                    data: (cohort) => ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: cohort.length,
                      itemBuilder: (context, index) {
                        final row = cohort[index];
                        final isSelected = row.profile.id == selectedId;
                        final sevColor = ClinicalTheme.severityColor(row.riskSeverity);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ClinicalTheme.primaryTeal.withValues(alpha: 0.14)
                                : ClinicalTheme.bgElevated.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? ClinicalTheme.primaryTeal
                                  : ClinicalTheme.borderSubtle,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            onTap: () => ref
                                .read(selectedPatientIdProvider.notifier)
                                .state = row.profile.id,
                            title: Text(
                              row.profile.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: ClinicalTheme.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'W${row.gestationalWeek} • ${row.phcCenter}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: ClinicalTheme.textSecondary,
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: sevColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                row.riskSeverity.priorityTier,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: sevColor,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Right pane: Deep-Dive Clinical Workbench
        Expanded(
          child: bundleAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading patient dossier: $e')),
            data: (bundle) {
              if (bundle == null) {
                return const Center(
                  child: Text('Select a mother from the cohort to inspect.'),
                );
              }
              final summary = bundle.summary;
              final sevColor = ClinicalTheme.severityColor(summary.riskSeverity);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Summary Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: ClinicalTheme.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: sevColor.withValues(alpha: 0.45)),
                      ),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: sevColor.withValues(alpha: 0.16),
                            child: Text(
                              summary.profile.fullName.isNotEmpty
                                  ? summary.profile.fullName[0].toUpperCase()
                                  : 'M',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: sevColor,
                              ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                summary.profile.fullName,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: ClinicalTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Gestation Week ${summary.gestationalWeek} • ${summary.phcCenter} • '
                                'ASHA: ${summary.ashaWorkerName} • MO: ${summary.doctorName}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: ClinicalTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: sevColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: sevColor.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              '${summary.riskSeverity.priorityTier} • Risk ${summary.latestRiskScore.toStringAsFixed(0)}/100',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: sevColor,
                              ),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () async {
                              final result = await ref
                                  .read(firebaseDesktopBridgeProvider)
                                  .sendFcmNotification(
                                    deviceToken: summary.profile.fcmToken,
                                    topic:
                                        'phc_${summary.phcCenter.toLowerCase().replaceAll(' ', '_')}',
                                    targetLabel:
                                        '${summary.profile.fullName} & ${summary.ashaWorkerName}',
                                    title: 'PHC Follow-up Instruction',
                                    body:
                                        'Doctor inspected your latest vitals & symptoms. Please contact ${summary.ashaWorkerName} or visit ${summary.phcCenter}.',
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      result.simulated
                                          ? '[Simulated FCM] Dispatched follow-up to ${result.targetLabel}'
                                          : 'FCM notification sent to ${result.targetLabel}',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.send_to_mobile_rounded, size: 16),
                            label: const Text('Dispatch FCM Care Note'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => showReferralHandoverSlipDialog(
                              context: context,
                              ref: ref,
                            ),
                            icon: const Icon(Icons.assignment_outlined, size: 16),
                            label: const Text('RCH Referral Slip'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const PatientReferralDispatchCard(),
                    const SizedBox(height: 16),
                    const DoctorFetalWombTwinPanel(),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: '3D Fetal & Womb Digital Twin',
                    ),
                    const SizedBox(height: 16),
                    // Phase 1: Guardrailed SBAR Clinical Triage Brief & Digital Twin Inspector
                    twinAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => Text('Digital Twin sync error: $e'),
                      data: (twinData) => Column(
                        children: [
                          SbarTriageBriefCard(bundle: bundle, twinData: twinData),
                          const ClinicalDecisionSupportFooter(
                            moduleTag: 'Guardrailed SBAR Triage',
                          ),
                          const SizedBox(height: 16),
                          DigitalTwinTrajectoryPanel(
                            forecast: twinData.forecast,
                            latestVitals: twinData.latestVitals,
                            hrAnomalies: twinData.hrAnomalies,
                          ),
                          const ClinicalDecisionSupportFooter(
                            moduleTag: '72h Digital Twin Forecaster',
                          ),
                          const SizedBox(height: 16),
                          HrAnomalyAgentCard(alerts: twinData.hrAnomalies),
                          const SizedBox(height: 16),
                          VernacularVoiceTriageFeed(logs: twinData.voiceLogs),
                          const ClinicalDecisionSupportFooter(
                            moduleTag: 'Vernacular Voice Triage',
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    // Split-pane charts row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 920) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: VitalsTelemetryChart(readings: bundle.vitalsHistory),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: EpdsTrendChart(records: bundle.epdsHistory),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            VitalsTelemetryChart(readings: bundle.vitalsHistory),
                            const SizedBox(height: 16),
                            EpdsTrendChart(records: bundle.epdsHistory),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    SubjectivePreeclampsiaCard(checkins: bundle.subjectiveCheckins),
                    const SizedBox(height: 16),
                    PphCompensatoryConsoleCard(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'PPH Compensatory Reserve',
                    ),
                    const SizedBox(height: 16),
                    BloodLossAuditPanel(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Gravimetric Blood Loss CV',
                    ),
                    const SizedBox(height: 16),
                    PostnatalVisionTriagePanel(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Postnatal Vision Triage',
                    ),
                    const SizedBox(height: 16),
                    const CufflessPttTrendPanel(),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Cuffless PTT Arterial Stiffness',
                    ),
                    const SizedBox(height: 16),
                    RemoteNstStripPanel(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Remote Doppler NST AI',
                    ),
                    const SizedBox(height: 16),
                    KickContractionMonitorPanel(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'TCN Labor & Kick Monitor',
                    ),
                    const SizedBox(height: 16),
                    CameraPpgInspectorPanel(
                      gestationalWeek: summary.gestationalWeek.toDouble(),
                    ),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Camera-PPG Vitals',
                    ),
                    const SizedBox(height: 16),
                    const AnemiaCohortQueuePanel(patientScoped: true),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'Anemia Conjunctiva/Nail CV',
                    ),
                    const SizedBox(height: 16),
                    MetabolicGlycemicPanel(bundle: bundle),
                    const ClinicalDecisionSupportFooter(
                      moduleTag: 'DIPSI Metabolic Forecaster',
                    ),
                    const SizedBox(height: 16),
                    PrescriptionSafetyCard(prescriptions: bundle.prescriptions),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
