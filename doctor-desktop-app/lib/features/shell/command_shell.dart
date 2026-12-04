import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/service_providers.dart';
import '../../core/services/firebase_desktop_bridge.dart';
import '../../core/services/supabase_desktop_service.dart';
import '../../core/theme/clinical_theme.dart';
import '../anemia_queue/providers/anemia_providers.dart';
import '../anemia_queue/widgets/anemia_cohort_queue_panel.dart';
import '../cohort/screens/cohort_registry_view.dart';
import '../district_analytics/screens/district_rch_analytics_view.dart';
import '../gateway/screens/medmesh_gateway_view.dart';
import '../inspector/screens/patient_inspector_view.dart';
import '../pph_console/providers/pph_providers.dart';
import '../referral_dispatch/providers/referral_dispatch_providers.dart';
import '../referral_dispatch/screens/referral_dispatch_view.dart';
import '../triage/providers/triage_providers.dart';
import '../triage/screens/triage_queue_view.dart';
import '../triage/widgets/sos_alarm_banner.dart';

class CommandShell extends ConsumerStatefulWidget {
  const CommandShell({super.key});

  @override
  ConsumerState<CommandShell> createState() => _CommandShellState();
}

class _CommandShellState extends ConsumerState<CommandShell> {
  bool _railExtended = true;

  static const _titles = [
    'Triage Queue • P0 / P1 / P2 Live Alerts',
    'Patient & ASHA Cohort Registry',
    'Patient Deep-Dive Inspector',
    'Anemia & Iron-Sucrose Referral Queue',
    'Chiguru Monsoon & Terrain Referral Dispatch',
    'District RCH / NHM Maternal Audit Analytics',
    'MedMesh PHC Gateway Status',
  ];

  @override
  Widget build(BuildContext context) {
    final activeIndex = ref.watch(activeNavigationIndexProvider);
    final stats = ref.watch(triageStatsProvider);
    final anemiaReferrals = (ref.watch(anemiaQueueProvider).valueOrNull ?? const [])
        .where((e) => e.screening.needsIronSucroseReferral && !e.ironSucroseApproved)
        .length;
    final alerts = ref.watch(triageAlertsProvider).valueOrNull ?? const [];
    final muted = ref.watch(alarmMutedProvider);
    final syncMode =
        ref.watch(cloudSyncModeProvider).valueOrNull ?? CloudSyncMode.demoFallback;
    final bridgeState =
        ref.watch(firebaseBridgeStateProvider).valueOrNull ?? BridgeConnectionState.simulatedDemo;

    final activeP0Alerts = alerts.where((a) => a.isUnacknowledgedP0).toList();
    final isCompactWindow = MediaQuery.sizeOf(context).width < 1100;
    final effectiveExtended = !isCompactWindow && _railExtended;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: effectiveExtended,
            minWidth: 72,
            minExtendedWidth: 236,
            selectedIndex: activeIndex,
            onDestinationSelected: (idx) =>
                ref.read(activeNavigationIndexProvider.notifier).state = idx,
            leading: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: ClinicalTheme.primaryTeal.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: ClinicalTheme.primaryTeal.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Icon(
                          Icons.local_hospital_rounded,
                          color: ClinicalTheme.primaryTeal,
                          size: 20,
                        ),
                      ),
                      if (effectiveExtended) ...[
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CHIGURU PHC',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: ClinicalTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Doctor Command Desk',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: ClinicalTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  IconButton(
                    tooltip: effectiveExtended ? 'Collapse Sidebar' : 'Expand Sidebar',
                    onPressed: () => setState(() => _railExtended = !_railExtended),
                    icon: Icon(
                      effectiveExtended
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: ClinicalTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            destinations: [
              NavigationRailDestination(
                icon: Badge(
                  isLabelVisible: stats.totalActive > 0,
                  label: Text('${stats.totalActive}'),
                  backgroundColor:
                      stats.p0Count > 0 ? ClinicalTheme.p0Red : ClinicalTheme.p1Amber,
                  child: const Icon(Icons.notifications_active_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: stats.totalActive > 0,
                  label: Text('${stats.totalActive}'),
                  backgroundColor:
                      stats.p0Count > 0 ? ClinicalTheme.p0Red : ClinicalTheme.p1Amber,
                  child: const Icon(Icons.notifications_active_rounded),
                ),
                label: const Text('Triage Queue'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.groups_outlined),
                selectedIcon: Icon(Icons.groups_rounded),
                label: Text('Cohort Registry'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.biotech_outlined),
                selectedIcon: Icon(Icons.biotech_rounded),
                label: Text('Patient Inspector'),
              ),
              NavigationRailDestination(
                icon: Badge(
                  isLabelVisible: anemiaReferrals > 0,
                  label: Text('$anemiaReferrals'),
                  backgroundColor: ClinicalTheme.p0Red,
                  child: const Icon(Icons.bloodtype_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: anemiaReferrals > 0,
                  label: Text('$anemiaReferrals'),
                  backgroundColor: ClinicalTheme.p0Red,
                  child: const Icon(Icons.bloodtype_rounded),
                ),
                label: const Text('Anemia Queue'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping_rounded),
                label: Text('Referral & Fleet'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.assessment_outlined),
                selectedIcon: Icon(Icons.assessment_rounded),
                label: Text('RCH Audit'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.hub_outlined),
                selectedIcon: Icon(Icons.hub_rounded),
                label: Text('MedMesh Gateway'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                _CommandHeaderBar(
                  title: _titles[activeIndex],
                  syncMode: syncMode,
                  bridgeState: bridgeState,
                  muted: muted,
                  onToggleMute: () {
                    final next = !muted;
                    ref.read(alarmMutedProvider.notifier).state = next;
                    ref.read(alarmChimeServiceProvider).setMuted(next);
                  },
                  onSimulateP0Cascade: () => _triggerP0CascadeDemo(context),
                ),
                if (activeP0Alerts.isNotEmpty)
                  SosAlarmBanner(
                    alert: activeP0Alerts.first,
                    muted: muted,
                    onToggleMute: () {
                      final next = !muted;
                      ref.read(alarmMutedProvider.notifier).state = next;
                      ref.read(alarmChimeServiceProvider).setMuted(next);
                    },
                    onAcknowledge: () => ref
                        .read(triageAlertsProvider.notifier)
                        .acknowledge(activeP0Alerts.first.alertId),
                    onInspect: () {
                      ref.read(selectedPatientIdProvider.notifier).state =
                          activeP0Alerts.first.patientId;
                      ref.read(activeNavigationIndexProvider.notifier).state = 2;
                    },
                  ),
                Expanded(
                  child: IndexedStack(
                    index: activeIndex,
                    children: const [
                      TriageQueueView(),
                      CohortRegistryView(),
                      PatientInspectorView(),
                      AnemiaCohortQueuePanel(),
                      ReferralDispatchView(),
                      DistrictRchAnalyticsView(),
                      MedMeshGatewayView(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _triggerP0CascadeDemo(BuildContext context) {
    const targetPatientId = 'pat-lakshmi';
    final now = DateTime.now().toUtc();

    ref.read(triageAlertsProvider.notifier).simulateIncomingP0Alert();
    ref.read(selectedPatientIdProvider.notifier).state = targetPatientId;

    final simPph = PphShockAssessment(
      id: 'sim-pph-${now.millisecondsSinceEpoch}',
      patientId: targetPatientId,
      assessedAt: now,
      heartRateBpm: 132,
      systolicBp: 88,
      shockIndex: 1.50,
      ppgPerfusionIndex: 0.42,
      dicroticNotchPresent: false,
      compensatoryReserveScore: 22.0,
      riskTier: PphRiskTier.criticalPph,
      estimatedMinutesToDecompensation: 14,
    );
    ref.read(simulatedPphAssessmentsProvider.notifier).state = [simPph];

    ref
        .read(referralDispatchProvider.notifier)
        .simulateAgumbeP0Cascade(targetPatientId);

    ref.read(activeNavigationIndexProvider.notifier).state = 2;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Live P0 Cascade Simulated: SOS Alarm + SBAR + PPH Reserve Warning + Agumbe Ghat 108 Route',
        ),
        backgroundColor: ClinicalTheme.p0Red,
      ),
    );
  }
}

class _CommandHeaderBar extends StatelessWidget {
  final String title;
  final CloudSyncMode syncMode;
  final BridgeConnectionState bridgeState;
  final bool muted;
  final VoidCallback onToggleMute;
  final VoidCallback onSimulateP0Cascade;

  const _CommandHeaderBar({
    required this.title,
    required this.syncMode,
    required this.bridgeState,
    required this.muted,
    required this.onToggleMute,
    required this.onSimulateP0Cascade,
  });

  @override
  Widget build(BuildContext context) {
    final liveSupabase = syncMode == CloudSyncMode.liveConnected;
    final liveFirebase = bridgeState == BridgeConnectionState.streaming;
    final timeStr = DateFormat('EEE, MMM d • HH:mm').format(DateTime.now());

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: ClinicalTheme.bgSurface,
        border: Border(bottom: BorderSide(color: ClinicalTheme.borderSubtle)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: ClinicalTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _StatusPill(
            label: liveSupabase ? 'Supabase Live' : 'Demo Fallback',
            color: liveSupabase ? ClinicalTheme.safeGreen : ClinicalTheme.p1Amber,
            icon: Icons.storage_rounded,
          ),
          const SizedBox(width: 8),
          _StatusPill(
            label: liveFirebase ? 'RTDB SSE Live' : 'Firebase Bridge Ready',
            color: liveFirebase ? ClinicalTheme.accentBlue : ClinicalTheme.textSecondary,
            icon: Icons.bolt_rounded,
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ClinicalTheme.p0Red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressed: onSimulateP0Cascade,
            icon: const Icon(Icons.emergency_rounded, size: 15),
            label: const Text('Simulate Live P0 Emergency'),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: muted ? 'Unmute P0 Audio Chime' : 'Mute P0 Audio Chime',
            onPressed: onToggleMute,
            icon: Icon(
              muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: muted ? ClinicalTheme.p1Amber : ClinicalTheme.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            timeStr,
            style: const TextStyle(fontSize: 12, color: ClinicalTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
