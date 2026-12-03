import 'dart:io';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../anemia_queue/providers/anemia_providers.dart';
import '../../asha_ops/providers/asha_ops_providers.dart';
import '../../cohort/models/cohort_patient_summary.dart';
import '../../cohort/providers/cohort_providers.dart';
import '../../postnatal_audit/providers/postnatal_audit_providers.dart';
import '../../pph_console/providers/pph_providers.dart';
import '../../triage/providers/triage_providers.dart';

class PhcCohortBreakdown {
  final String phcName;
  final int totalMothers;
  final int highRiskCount;
  final int ashaVisitsCount;

  const PhcCohortBreakdown({
    required this.phcName,
    required this.totalMothers,
    required this.highRiskCount,
    required this.ashaVisitsCount,
  });
}

class DistrictRchMetrics {
  final int totalCohort;
  final int p0Count;
  final int p1Count;
  final int preeclampsiaDriftCount;
  final int severeAnemiaCount;
  final int gdmDipsiCount;
  final int postpartumPphCount;
  final double avgP0AckLatencyMin;
  final double ashaVisitCompletionPct;
  final double medmeshSyncRecoveryPct;
  final List<PhcCohortBreakdown> phcBreakdown;
  final List<CohortPatientSummary> highRiskLineList;

  const DistrictRchMetrics({
    required this.totalCohort,
    required this.p0Count,
    required this.p1Count,
    required this.preeclampsiaDriftCount,
    required this.severeAnemiaCount,
    required this.gdmDipsiCount,
    required this.postpartumPphCount,
    required this.avgP0AckLatencyMin,
    required this.ashaVisitCompletionPct,
    required this.medmeshSyncRecoveryPct,
    required this.phcBreakdown,
    required this.highRiskLineList,
  });
}

final districtRchMetricsProvider = Provider<DistrictRchMetrics>((ref) {
  final cohort = ref.watch(cohortRegistryProvider).valueOrNull ??
      DemoClinicalSeed.initialCohort();
  final triageAlerts = ref.watch(triageAlertsProvider).valueOrNull ?? const [];
  final anemiaList = ref.watch(anemiaQueueProvider).valueOrNull ?? const [];
  final pphList = ref.watch(allPphAssessmentsProvider).valueOrNull ?? const [];
  final bloodLossList =
      ref.watch(allBloodLossLogsProvider).valueOrNull ?? const [];
  final ashaVisits = ref.watch(ashaFieldVisitsProvider).valueOrNull ??
      DemoClinicalSeed.ashaFieldVisits();

  final twinMap = DemoClinicalSeed.digitalTwinForecastsByPatient();
  final metabolicMap = DemoClinicalSeed.metabolicLogsByPatient();

  final p0Count =
      cohort.where((c) => c.riskSeverity == RiskSeverity.critical).length;
  final p1Count = cohort.where((c) => c.riskSeverity == RiskSeverity.high).length;

  final preeclampsiaDriftCount = twinMap.values
      .where((f) => f.bpDriftDelta >= 12.0 || f.preeclampsiaRisk72h >= 60.0)
      .length;

  final severeAnemiaCount = anemiaList
      .where((a) => a.screening.anemiaTier == AnemiaTier.severe || a.screening.estimatedHbGdl < 7.0)
      .length;

  final gdmDipsiCount = metabolicMap.values
      .where(
        (logs) =>
            logs.isNotEmpty &&
            (logs.last.postprandial2hMgDl > 120.0 || logs.last.ogtt75gFlag),
      )
      .length;

  final pphPatients = <String>{
    ...pphList.where((p) => p.riskTier.isUrgent).map((p) => p.patientId),
    ...bloodLossList
        .where((b) => b.cumulative24hMl >= 500.0)
        .map((b) => b.patientId),
  };

  final ackedP0 = triageAlerts
      .where((a) => a.severity == RiskSeverity.critical && a.acknowledgedAt != null)
      .toList();
  final avgAckMin = ackedP0.isEmpty
      ? 3.8
      : ackedP0
              .map((a) =>
                  a.acknowledgedAt!.difference(a.packet.recordedAt).inSeconds /
                  60.0)
              .reduce((a, b) => a + b) /
          ackedP0.length;

  final ackedVisits = ashaVisits.where((v) => v.doctorInstructionAcked).length;
  final ashaCompletionPct = ashaVisits.isEmpty
      ? 100.0
      : ((ackedVisits / ashaVisits.length) * 100.0).clamp(0.0, 100.0);

  final offlineRecovered = ashaVisits
      .where((v) => v.syncTransport != AshaSyncTransport.supabaseDirect)
      .length;
  final medmeshRecoveryPct = ashaVisits.isEmpty
      ? 100.0
      : ((offlineRecovered / ashaVisits.length) * 100.0).clamp(0.0, 100.0);

  const phcs = [
    'Thirthahalli PHC',
    'Sagara CHC',
    'Hosanagara PHC',
    'Sringeri PHC',
  ];

  final breakdown = phcs.map((phc) {
    final inPhc = cohort.where((c) => c.phcCenter == phc).toList();
    final highRisk = inPhc
        .where((c) =>
            c.riskSeverity == RiskSeverity.critical ||
            c.riskSeverity == RiskSeverity.high)
        .length;
    final visitsCount = ashaVisits
        .where((v) =>
            v.village.toLowerCase().contains(phc.split(' ').first.toLowerCase()))
        .length;
    return PhcCohortBreakdown(
      phcName: phc,
      totalMothers: inPhc.length,
      highRiskCount: highRisk,
      ashaVisitsCount: visitsCount,
    );
  }).toList();

  final highRiskLineList = cohort
      .where((c) =>
          c.riskSeverity == RiskSeverity.critical ||
          c.riskSeverity == RiskSeverity.high)
      .toList();

  return DistrictRchMetrics(
    totalCohort: cohort.length,
    p0Count: p0Count,
    p1Count: p1Count,
    preeclampsiaDriftCount: preeclampsiaDriftCount,
    severeAnemiaCount: severeAnemiaCount,
    gdmDipsiCount: gdmDipsiCount,
    postpartumPphCount: pphPatients.length,
    avgP0AckLatencyMin: avgAckMin.abs(),
    ashaVisitCompletionPct: ashaCompletionPct,
    medmeshSyncRecoveryPct: medmeshRecoveryPct,
    phcBreakdown: breakdown,
    highRiskLineList: highRiskLineList,
  );
});

String buildNhmLineListCsv(DistrictRchMetrics metrics) {
  final buffer = StringBuffer();
  buffer.writeln(
    'Patient ID,Mother Name,PHC Center,Gestational Week,ASHA Worker,Risk Tier,Risk Score,Last BP,SpO2 %,Hemoglobin g/dL',
  );
  for (final row in metrics.highRiskLineList) {
    buffer.writeln(
      [
        _csvEscape(row.profile.id),
        _csvEscape(row.profile.fullName),
        _csvEscape(row.phcCenter),
        'W${row.gestationalWeek}',
        _csvEscape(row.ashaWorkerName),
        row.riskSeverity.priorityTier,
        row.latestRiskScore.toStringAsFixed(1),
        _csvEscape(row.formattedBp),
        _csvEscape(row.formattedSpo2),
        _csvEscape(row.formattedHemoglobin),
      ].join(','),
    );
  }
  return buffer.toString();
}

String _csvEscape(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

Future<String?> saveNhmCsvReport(
  String csvContent, {
  Directory? overrideDirectory,
}) async {
  try {
    final dir = overrideDirectory ??
        (await getDownloadsDirectory()) ??
        await getApplicationDocumentsDirectory();
    final ts = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final file = File(
      '${dir.path}${Platform.pathSeparator}chiguru_nhm_rch_linelist_$ts.csv',
    );
    await file.writeAsString(csvContent);
    return file.path;
  } catch (_) {
    return null;
  }
}
