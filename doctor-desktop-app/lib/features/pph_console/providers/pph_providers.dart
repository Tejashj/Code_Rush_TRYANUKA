import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

final pphRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.pphShockAssessmentsTable,
  );
});

final simulatedPphAssessmentsProvider =
    StateProvider<List<PphShockAssessment>>((ref) => const []);

final allPphAssessmentsProvider =
    FutureProvider<List<PphShockAssessment>>((ref) async {
  ref.watch(pphRealtimeTickProvider);
  final simulated = ref.watch(simulatedPphAssessmentsProvider);
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchPphShockAssessments();
  final baseList = remote.isNotEmpty
      ? remote
      : DemoClinicalSeed.pphShockAssessmentsByPatient().values.expand((e) => e).toList();
  final list = [...simulated, ...baseList];

  // Trigger P0 chime if an unmobilized pre_crash_warning / critical_pph exists.
  final mobilized = ref.read(mobilizedPphProtocolIdsProvider);
  final hasUrgent = list.any((a) => a.riskTier.isUrgent && !mobilized.contains(a.id));
  if (hasUrgent && !ref.read(alarmMutedProvider)) {
    unawaited(ref.read(alarmChimeServiceProvider).triggerP0Chime(repeat: true));
  }

  return list;
});

final urgentPphAssessmentsProvider = Provider<List<PphShockAssessment>>((ref) {
  final all = ref.watch(allPphAssessmentsProvider).valueOrNull ?? const [];
  return all.where((a) => a.riskTier.isUrgent).toList();
});

final selectedPatientPphProvider =
    FutureProvider<List<PphShockAssessment>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  final all = await ref.watch(allPphAssessmentsProvider.future);
  return all.where((a) => a.patientId == patientId).toList();
});

final mobilizedPphProtocolIdsProvider = StateProvider<Set<String>>((ref) => const {});

class PphProtocolDispatcher {
  final Ref _ref;
  PphProtocolDispatcher(this._ref);

  Future<bool> mobilizeBloodBankAndOxytocin({
    required PphShockAssessment assessment,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    final note =
        'PPH PROTOCOL MOBILIZED for $patientName: Reserve ${assessment.compensatoryReserveScore.round()}/100, '
        'SI ${assessment.shockIndex.toStringAsFixed(2)}, ~${assessment.estimatedMinutesToDecompensation} min lead time. '
        'Reserve O-Neg / crossmatch blood bank + start Oxytocin protocol immediately.';

    await supabase.dispatchUrgentFetalOrder(
      orderCode: 'PPH_BLOOD_BANK_OXYTOCIN_PROTOCOL',
      patientId: assessment.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      notes: note,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: assessment.patientId,
      payload: {
        'type': 'pph_blood_bank_oxytocin',
        'assessment_id': assessment.id,
        'risk_tier': assessment.riskTier.dbValue,
        'shock_index': assessment.shockIndex,
        'instruction': note,
        'mobilized_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: fcmToken,
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '$patientName & $ashaWorkerName',
      title: 'CRITICAL PPH: Blood Bank & Oxytocin Protocol',
      body: note,
    );

    final existing = _ref.read(mobilizedPphProtocolIdsProvider);
    _ref.read(mobilizedPphProtocolIdsProvider.notifier).state = {
      ...existing,
      assessment.id,
    };
    _ref.read(alarmChimeServiceProvider).stopAlarm();
    return true;
  }
}

final pphProtocolDispatcherProvider = Provider<PphProtocolDispatcher>((ref) {
  return PphProtocolDispatcher(ref);
});
