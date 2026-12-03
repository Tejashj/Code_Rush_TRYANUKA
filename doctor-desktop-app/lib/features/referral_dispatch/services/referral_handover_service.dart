import 'dart:convert';
import 'dart:io';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/providers/service_providers.dart';
import '../../anemia_queue/providers/anemia_providers.dart';
import '../../digital_twin_inspector/providers/digital_twin_providers.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../../pph_console/providers/pph_providers.dart';
import '../../sbar_triage/providers/sbar_providers.dart';
import '../providers/referral_dispatch_providers.dart';

class GeneratedReferralHandover {
  final ClinicalReferralPacket packet;
  final String markdownSlip;
  final String htmlSlip;

  const GeneratedReferralHandover({
    required this.packet,
    required this.markdownSlip,
    required this.htmlSlip,
  });
}

class ReferralHandoverService {
  final Ref _ref;
  ReferralHandoverService(this._ref);

  Future<GeneratedReferralHandover> compileAndLog({
    required PatientClinicalBundle bundle,
    required DigitalTwinPatientData twinData,
    required ReferralDispatchItem dispatchItem,
  }) async {
    final profile = bundle.summary.profile;
    final latestV =
        bundle.vitalsHistory.isNotEmpty ? bundle.vitalsHistory.last : null;
    final anemiaList = (_ref.read(anemiaQueueProvider).valueOrNull ?? const [])
        .where((a) => a.screening.patientId == profile.id)
        .toList();
    final pphList = (_ref.read(allPphAssessmentsProvider).valueOrNull ?? const [])
        .where((p) => p.patientId == profile.id)
        .toList();

    final brief = _ref.read(sbarBriefMapProvider)[profile.id]?.valueOrNull ??
        _ref.read(sbarTriageBriefServiceProvider).buildRuleBasedBrief(
              bundle: bundle,
              forecast: twinData.forecast,
              hrAnomalies: twinData.hrAnomalies,
              voiceLogs: twinData.voiceLogs,
            );

    final flags = <String>[];
    if (twinData.forecast != null && twinData.forecast!.bpDriftDelta >= 12) {
      flags.add(
        'BP Drift +${twinData.forecast!.bpDriftDelta.round()} mmHg (72h Preeclampsia ${twinData.forecast!.preeclampsiaRisk72h.round()}%)',
      );
    }
    if (anemiaList.isNotEmpty &&
        anemiaList.first.screening.estimatedHbGdl < 10.0) {
      flags.add(
        'Anemia Hb ${anemiaList.first.screening.estimatedHbGdl.toStringAsFixed(1)} g/dL (${anemiaList.first.screening.anemiaTier.name})',
      );
    }
    if (pphList.isNotEmpty && pphList.first.riskTier.isUrgent) {
      flags.add(
        'PPH Reserve ${pphList.first.compensatoryReserveScore.round()}/100 (SI ${pphList.first.shockIndex.toStringAsFixed(2)})',
      );
    }
    if (bundle.epdsHistory.isNotEmpty &&
        bundle.epdsHistory.last.isEmergencyLocked) {
      flags.add('EPDS Emergency Lock (${bundle.epdsHistory.last.totalScore}/30)');
    }
    if (flags.isEmpty) {
      flags.add('Standard High-Risk Maternal Monitoring');
    }

    final vitalsSummary = latestV != null
        ? 'BP ${latestV.systolicBp.round()}/${latestV.diastolicBp.round()} mmHg | '
            'HR ${latestV.heartRate.round()} bpm | SpO₂ ${latestV.spO2.toStringAsFixed(1)}% | '
            'Hb ${latestV.hemoglobin.toStringAsFixed(1)} g/dL | FHR ${latestV.fetalHeartRate.round()} bpm'
        : 'Vitals pending';

    final sbarSummary =
        'S: ${brief.situation}\nB: ${brief.background}\nA: ${brief.assessment}\nR: ${brief.recommendation}';

    final now = DateTime.now().toUtc();
    final packet = ClinicalReferralPacket(
      packetId: 'rch-${profile.id}-${now.millisecondsSinceEpoch}',
      patientId: profile.id,
      patientName: profile.fullName,
      gestationalWeeks: bundle.summary.gestationalWeek,
      originFacility: dispatchItem.plan.originVillage,
      destinationFacility: dispatchItem.plan.targetFacilityName,
      urgencyTier: bundle.summary.riskSeverity.priorityTier,
      sbarSummary: sbarSummary,
      latestVitalsSummary: vitalsSummary,
      activeRiskFlags: flags,
      transportPlanId: dispatchItem.plan.id,
      generatedAt: now,
      authorizedDoctorName: bundle.summary.doctorName,
    );

    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    await supabase.logClinicalReferralPacket(packet);
    await firebase.writeDoctorInstructionToRtdb(
      district: bundle.summary.phcCenter,
      patientId: profile.id,
      payload: {
        'type': 'rch_referral_handover_slip',
        'packet_id': packet.packetId,
        'destination': packet.destinationFacility,
        'urgency_tier': packet.urgencyTier,
        'generated_at': now.toIso8601String(),
      },
    );
    await firebase.sendFcmNotification(
      deviceToken: profile.fcmToken,
      topic:
          'phc_${bundle.summary.phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel:
          '${profile.fullName} & ${bundle.summary.ashaWorkerName}',
      title: 'Official RCH Referral Handover Issued (${packet.urgencyTier})',
      body:
          'Transfer to ${packet.destinationFacility}. Authorized by ${packet.authorizedDoctorName}.',
    );

    return GeneratedReferralHandover(
      packet: packet,
      markdownSlip: buildMarkdownSlip(packet, dispatchItem.plan),
      htmlSlip: buildPrintableHtmlSlip(packet, dispatchItem.plan),
    );
  }

  static String buildMarkdownSlip(
    ClinicalReferralPacket packet,
    AmbulanceDispatchPlan plan,
  ) {
    final ts = DateFormat('yyyy-MM-dd HH:mm').format(packet.generatedAt.toLocal());
    return '''
# CHIGURU • OFFICIAL RCH / NHM MATERNAL REFERRAL HANDOVER SLIP
- **Packet ID:** `${packet.packetId}`
- **Generated:** $ts
- **Urgency Tier:** **${packet.urgencyTier}**
- **Mother:** ${packet.patientName} (ID: `${packet.patientId}`) • **Gestation:** Week ${packet.gestationalWeeks}
- **Origin PHC:** ${packet.originFacility}
- **Receiving Facility:** ${packet.destinationFacility} (${plan.facilityTier.displayLabel})
- **Transport Unit:** ${plan.ambulanceAssigned} • **ETA:** ${plan.estimatedEtaMinutes} mins (${plan.monsoonHazardLevel.displayLabel})
- **Authorized Clinician:** ${packet.authorizedDoctorName}

## Latest Vitals
${packet.latestVitalsSummary}

## Active Clinical Risk Flags
${packet.activeRiskFlags.map((f) => '- $f').join('\n')}

## SBAR Clinical Handover
${packet.sbarSummary}

> *Route Note:* ${plan.routeNotes}
''';
  }

  static String buildPrintableHtmlSlip(
    ClinicalReferralPacket packet,
    AmbulanceDispatchPlan plan,
  ) {
    const esc = HtmlEscape();
    final ts = DateFormat('yyyy-MM-dd HH:mm').format(packet.generatedAt.toLocal());
    final flagsHtml = packet.activeRiskFlags
        .map((f) => '<li>${esc.convert(f)}</li>')
        .join();

    return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>RCH Maternal Referral Slip - ${esc.convert(packet.patientName)}</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 28px; color: #111827; }
  .header { border-bottom: 3px solid #0f766e; padding-bottom: 10px; margin-bottom: 16px; }
  .badge { display: inline-block; background: #dc2626; color: #fff; padding: 3px 10px; border-radius: 6px; font-weight: 700; }
  .box { border: 1px solid #cbd5e1; border-radius: 8px; padding: 12px 16px; margin-bottom: 12px; }
  pre { white-space: pre-wrap; font-family: inherit; margin: 0; }
</style>
</head>
<body>
  <div class="header">
    <h2>CHIGURU • OFFICIAL RCH / NHM MATERNAL REFERRAL SLIP</h2>
    <div>Packet: <strong>${esc.convert(packet.packetId)}</strong> | Generated: $ts | <span class="badge">${esc.convert(packet.urgencyTier)}</span></div>
  </div>
  <div class="box">
    <strong>Mother:</strong> ${esc.convert(packet.patientName)} (Week ${packet.gestationalWeeks})<br>
    <strong>Origin PHC:</strong> ${esc.convert(packet.originFacility)} &rarr; <strong>Destination:</strong> ${esc.convert(packet.destinationFacility)}<br>
    <strong>Ambulance:</strong> ${esc.convert(plan.ambulanceAssigned)} (ETA ${plan.estimatedEtaMinutes} min • ${esc.convert(plan.monsoonHazardLevel.displayLabel)})<br>
    <strong>Authorized By:</strong> ${esc.convert(packet.authorizedDoctorName)}
  </div>
  <div class="box"><strong>Latest Vitals:</strong><br>${esc.convert(packet.latestVitalsSummary)}</div>
  <div class="box"><strong>Active Risk Flags:</strong><ul>$flagsHtml</ul></div>
  <div class="box"><strong>SBAR Clinical Handover:</strong><pre>${esc.convert(packet.sbarSummary)}</pre></div>
</body>
</html>''';
  }

  static Future<String?> saveSlipFile({
    required String fileName,
    required String content,
    Directory? overrideDirectory,
  }) async {
    try {
      final dir = overrideDirectory ??
          (await getDownloadsDirectory()) ??
          await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsString(content);
      return file.path;
    } catch (_) {
      return null;
    }
  }
}

final referralHandoverServiceProvider = Provider<ReferralHandoverService>((ref) {
  return ReferralHandoverService(ref);
});
