import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/extensions/chiguru_shared_extensions.dart';
import '../../../core/providers/service_providers.dart';

final nstRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.dopplerNstStripsTable,
  );
});

final selectedPatientNstProvider =
    FutureProvider<List<DopplerNstResult>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(nstRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchDopplerNstStrips(patientId: patientId);
  if (remote.isNotEmpty) return remote;

  final demo = DemoClinicalSeed.dopplerNstStripsByPatient();
  return demo[patientId] ?? const [];
});

final acknowledgedNstIdsProvider = StateProvider<Set<String>>((ref) => const {});

class NstOrderDispatcher {
  final Ref _ref;
  NstOrderDispatcher(this._ref);

  Future<bool> acknowledgeAndOrderPrep({
    required DopplerNstResult strip,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    final note =
        'NST ${strip.nstClassification.displayLabel} acknowledged for $patientName '
        '(Baseline ${strip.baselineFhrBpm.round()} bpm, Decels ${strip.decelerationsCount}). '
        'Order emergency obstetric ultrasound & delivery prep.';

    await supabase.dispatchUrgentFetalOrder(
      orderCode: 'NST_EMERGENCY_ULTRASOUND_PREP',
      patientId: strip.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Obstetrician',
      notes: note,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: strip.patientId,
      payload: {
        'type': 'nst_emergency_order',
        'strip_id': strip.id,
        'classification': strip.nstClassification.wireValue,
        'instruction': note,
        'ordered_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: fcmToken,
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '$patientName & $ashaWorkerName',
      title: 'Urgent NST Order: Ultrasound & Delivery Prep',
      body: note,
    );

    final existing = _ref.read(acknowledgedNstIdsProvider);
    _ref.read(acknowledgedNstIdsProvider.notifier).state = {
      ...existing,
      strip.id,
    };
    return true;
  }
}

final nstOrderDispatcherProvider = Provider<NstOrderDispatcher>((ref) {
  return NstOrderDispatcher(ref);
});
