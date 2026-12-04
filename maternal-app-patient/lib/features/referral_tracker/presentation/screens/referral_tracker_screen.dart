import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/referral_tracker/services/referral_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReferralTrackerScreen extends StatefulWidget {
  const ReferralTrackerScreen({super.key});

  @override
  State<ReferralTrackerScreen> createState() => _ReferralTrackerScreenState();
}

class _ReferralTrackerScreenState extends State<ReferralTrackerScreen> {
  Timer? _countdownTicker;
  DateTime _now = DateTime.now().toUtc();

  String get _patientId =>
      LocalAuthService.effectivePatientId ?? 'pat_chiguru_001';

  @override
  void initState() {
    super.initState();
    _countdownTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now().toUtc());
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    super.dispose();
  }

  Color _hazardColor(MonsoonHazardLevel level) {
    switch (level) {
      case MonsoonHazardLevel.clear:
        return AppColors.tealAccent;
      case MonsoonHazardLevel.heavyRainSlip:
        return Colors.orange.shade700;
      case MonsoonHazardLevel.landslideDetour:
        return Colors.deepOrange.shade700;
      case MonsoonHazardLevel.bridgeSubmerged:
        return Colors.red.shade700;
    }
  }

  void _showRchSlipSheet(BuildContext context, ClinicalReferralPacket packet) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.5,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.assignment_turned_in_rounded,
                        color: AppColors.primary, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Official RCH / NHM Referral Handover Slip',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'Packet ID: ${packet.packetId} • ${packet.urgencyTier}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _SlipRow(
                  label: 'Patient',
                  value:
                      '${packet.patientName} (${packet.gestationalWeeks} wks)',
                ),
                _SlipRow(label: 'Origin PHC', value: packet.originFacility),
                _SlipRow(
                  label: 'Destination',
                  value: packet.destinationFacility,
                ),
                _SlipRow(
                  label: 'Latest Vitals',
                  value: packet.latestVitalsSummary,
                ),
                _SlipRow(
                  label: 'Authorized By',
                  value: packet.authorizedDoctorName,
                ),
                _SlipRow(
                  label: 'Generated At',
                  value: DateFormat('dd MMM yyyy, hh:mm a')
                      .format(packet.generatedAt.toLocal()),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Clinical SBAR Handover',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    packet.sbarSummary,
                    style: const TextStyle(fontSize: 13, height: 1.45),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: packet.activeRiskFlags
                      .map(
                        (flag) => Chip(
                          label: Text(flag, style: const TextStyle(fontSize: 12)),
                          backgroundColor: Colors.red.withValues(alpha: 0.1),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close Referral Slip'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text(
          'Chiguru Referral & 108 Tracker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLiveDoctorOrdersBanner(),
          const SizedBox(height: 16),
          StreamBuilder<List<AmbulanceDispatchPlan>>(
            stream: ReferralTrackerService.instance.watchDispatches(_patientId),
            builder: (context, dispatchSnap) {
              final dispatches = dispatchSnap.data ?? const [];
              if (dispatches.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No active ambulance dispatches.'),
                  ),
                );
              }
              return Column(
                children: dispatches
                    .map((plan) => _buildDispatchCard(plan))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<ClinicalReferralPacket>>(
            stream:
                ReferralTrackerService.instance.watchReferralPackets(_patientId),
            builder: (context, packetSnap) {
              final packets = packetSnap.data ?? const [];
              if (packets.isEmpty) return const SizedBox.shrink();
              final latest = packets.first;
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Government RCH Referral Packet Ready',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${latest.originFacility} -> ${latest.destinationFacility}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showRchSlipSheet(context, latest),
                          icon: const Icon(Icons.description_rounded),
                          label: const Text(
                            'View Official RCH Referral Handover Slip',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLiveDoctorOrdersBanner() {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: ReferralTrackerService.instance.watchLiveDoctorOrders(_patientId),
      builder: (context, snapshot) {
        final order = snapshot.data;
        final text = order != null
            ? (order['sbar_note'] ??
                    order['instruction'] ??
                    'Doctor order active')
                .toString()
            : 'Live Firebase RTDB channel listening for PHC / District OBG transfer orders.';

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_hospital_rounded, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live Doctor Transfer Orders',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDispatchCard(AmbulanceDispatchPlan plan) {
    final hazardColor = _hazardColor(plan.monsoonHazardLevel);
    final eta = ReferralTrackerService.instance
        .computeRemainingEtaMinutes(plan, now: _now);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.red.withValues(alpha: 0.12),
                  child: const Icon(Icons.airport_shuttle_rounded,
                      color: Colors.red),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.ambulanceAssigned,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '${plan.status.displayLabel} • ${plan.facilityTier.displayLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$eta min ETA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              'From: ${plan.originVillage}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'To: ${plan.targetFacilityName}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hazardColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: hazardColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.thunderstorm_rounded, color: hazardColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monsoon Corridor: ${plan.monsoonHazardLevel.displayLabel}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: hazardColor,
                          ),
                        ),
                        if (plan.routeNotes.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            plan.routeNotes,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlipRow extends StatelessWidget {
  final String label;
  final String value;

  const _SlipRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
