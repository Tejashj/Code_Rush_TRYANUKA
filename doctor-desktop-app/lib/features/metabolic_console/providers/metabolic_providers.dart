import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

final metabolicRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.metabolicGlycemicLogsTable,
  );
});

final selectedPatientMetabolicProvider =
    FutureProvider<List<MetabolicGlycemicLog>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(metabolicRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchMetabolicGlycemicLogs(patientId: patientId);
  if (remote.isNotEmpty) return remote;

  final demo = DemoClinicalSeed.metabolicLogsByPatient();
  return demo[patientId] ?? const [];
});

final prescribedMetabolicIdsProvider = StateProvider<Set<String>>((ref) => const {});

class MetabolicProtocolDispatcher {
  final Ref _ref;
  MetabolicProtocolDispatcher(this._ref);

  Future<void> prescribeDipsiMntOrInsulin({
    required MetabolicGlycemicLog log,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    final note =
        'DIPSI GDM Protocol for $patientName (Fasting ${log.fastingGlucoseMgDl.round()} mg/dL, '
        '2h-PP ${log.postprandial2hMgDl.round()} mg/dL, TSH ${log.tshMiuL.toStringAsFixed(1)} mIU/L): '
        'Initiate Medical Nutrition Therapy (MNT) & schedule Metformin/Insulin titration review.';

    await supabase.issueMetabolicProtocol(
      patientId: log.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      protocolNotes: note,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: log.patientId,
      payload: {
        'type': 'dipsi_gdm_protocol',
        'log_id': log.id,
        'gdm_risk_tier': log.gdmRiskTier.wireValue,
        'instruction': note,
        'prescribed_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: fcmToken,
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '$patientName & $ashaWorkerName',
      title: 'DIPSI GDM / MNT Care Plan Prescribed',
      body: note,
    );

    _ref.read(prescribedMetabolicIdsProvider.notifier).state = {
      ..._ref.read(prescribedMetabolicIdsProvider),
      log.id,
    };
  }
}

final metabolicProtocolDispatcherProvider =
    Provider<MetabolicProtocolDispatcher>((ref) {
  return MetabolicProtocolDispatcher(ref);
});
