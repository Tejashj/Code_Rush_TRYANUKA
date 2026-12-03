import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

final postnatalRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) =>
        table == ChiguruSchema.bloodLossLogsTable ||
        table == ChiguruSchema.postnatalVisionScreeningsTable,
  );
});

final allBloodLossLogsProvider =
    FutureProvider<List<BloodLossGravimetricLog>>((ref) async {
  ref.watch(postnatalRealtimeTickProvider);
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchBloodLossLogs();
  if (remote.isNotEmpty) return remote;
  return DemoClinicalSeed.bloodLossLogsByPatient().values.expand((e) => e).toList();
});

/// Latest blood loss log per patient where cumulative 24h >= 500 mL.
final bloodLossTriageAlertsProvider =
    Provider<List<BloodLossGravimetricLog>>((ref) {
  final all = ref.watch(allBloodLossLogsProvider).valueOrNull ?? const [];
  final latestByPatient = <String, BloodLossGravimetricLog>{};
  for (final log in all) {
    final existing = latestByPatient[log.patientId];
    if (existing == null || log.capturedAt.isAfter(existing.capturedAt)) {
      latestByPatient[log.patientId] = log;
    }
  }
  return latestByPatient.values
      .where((log) => log.cumulative24hMl >= 500.0 || log.pphAlertTriggered)
      .toList();
});

final selectedPatientBloodLossProvider =
    FutureProvider<List<BloodLossGravimetricLog>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  final all = await ref.watch(allBloodLossLogsProvider.future);
  return all.where((e) => e.patientId == patientId).toList()
    ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
});

final selectedPatientPostnatalVisionProvider =
    FutureProvider<List<PostnatalVisionScreening>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(postnatalRealtimeTickProvider);
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchPostnatalVisionScreenings(patientId: patientId);
  if (remote.isNotEmpty) return remote;
  return DemoClinicalSeed.postnatalVisionScreeningsByPatient()[patientId] ?? const [];
});

final pphBundleInitiatedIdsProvider = StateProvider<Set<String>>((ref) => const {});
final nicuReservedIdsProvider = StateProvider<Set<String>>((ref) => const {});
final woundReviewOrderedIdsProvider = StateProvider<Set<String>>((ref) => const {});

class PostnatalActionDispatcher {
  final Ref _ref;
  PostnatalActionDispatcher(this._ref);

  Future<void> initiatePphBundle({
    required BloodLossGravimetricLog log,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final note =
        'PPH BUNDLE INITIATED for $patientName (Cumulative ${log.cumulative24hMl.round()} mL, '
        '${log.lochiaStage.displayLabel}): Administer Uterotonics + IV TXA 1g + Fluid Resuscitation.';
    await _dispatch(
      orderCode: 'PPH_BUNDLE_UTEROTONICS_TXA_FLUIDS',
      rtdbType: 'pph_bundle_order',
      patientId: log.patientId,
      phcCenter: phcCenter,
      targetLabel: '$patientName & $ashaWorkerName',
      fcmToken: fcmToken,
      title: 'PPH Bundle Initiated (Uterotonics + TXA)',
      note: note,
    );
    _ref.read(pphBundleInitiatedIdsProvider.notifier).state = {
      ..._ref.read(pphBundleInitiatedIdsProvider),
      log.id,
    };
  }

  Future<void> reserveNicuPhototherapy({
    required PostnatalVisionScreening screening,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final bili = screening.bilirubinMgDl?.toStringAsFixed(1) ?? 'N/A';
    final note =
        'NICU PHOTOTHERAPY RESERVED for newborn of $patientName '
        '(Transcutaneous Bilirubin $bili mg/dL, ${screening.jaundiceZone.displayLabel}).';
    await _dispatch(
      orderCode: 'NICU_PHOTOTHERAPY_RESERVED',
      rtdbType: 'nicu_phototherapy_order',
      patientId: screening.patientId,
      phcCenter: phcCenter,
      targetLabel: '$patientName & $ashaWorkerName',
      fcmToken: fcmToken,
      title: 'NICU Phototherapy Unit Reserved',
      note: note,
    );
    _ref.read(nicuReservedIdsProvider.notifier).state = {
      ..._ref.read(nicuReservedIdsProvider),
      screening.id,
    };
  }

  Future<void> prescribeWoundReview({
    required PostnatalVisionScreening screening,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final note =
        'Targeted Wound Culture & Antibiotic Review ordered for $patientName '
        '(C-section incision: ${screening.woundStatus.displayLabel}).';
    await _dispatch(
      orderCode: 'WOUND_CULTURE_ANTIBIOTIC_REVIEW',
      rtdbType: 'wound_culture_review',
      patientId: screening.patientId,
      phcCenter: phcCenter,
      targetLabel: '$patientName & $ashaWorkerName',
      fcmToken: fcmToken,
      title: 'Postnatal Wound Culture & Antibiotic Order',
      note: note,
    );
    _ref.read(woundReviewOrderedIdsProvider.notifier).state = {
      ..._ref.read(woundReviewOrderedIdsProvider),
      screening.id,
    };
  }

  Future<void> _dispatch({
    required String orderCode,
    required String rtdbType,
    required String patientId,
    required String phcCenter,
    required String targetLabel,
    required String? fcmToken,
    required String title,
    required String note,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    await supabase.dispatchUrgentFetalOrder(
      orderCode: orderCode,
      patientId: patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      notes: note,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: patientId,
      payload: {
        'type': rtdbType,
        'instruction': note,
        'dispatched_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: fcmToken,
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: targetLabel,
      title: title,
      body: note,
    );
  }
}

final postnatalActionDispatcherProvider =
    Provider<PostnatalActionDispatcher>((ref) {
  return PostnatalActionDispatcher(ref);
});
