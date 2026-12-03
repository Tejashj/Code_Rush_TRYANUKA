import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/extensions/chiguru_shared_extensions.dart';
import '../../../core/providers/service_providers.dart';

final kickContractionRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.kickContractionLogsTable,
  );
});

final allKickContractionLogsProvider =
    FutureProvider<List<FetalKickContractionLog>>((ref) async {
  ref.watch(kickContractionRealtimeTickProvider);
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchKickContractionLogs();
  if (remote.isNotEmpty) return remote;

  final demoMap = DemoClinicalSeed.kickContractionLogsByPatient();
  return demoMap.values.expand((e) => e).toList();
});

final selectedPatientKickContractionProvider =
    FutureProvider<List<FetalKickContractionLog>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  final all = await ref.watch(allKickContractionLogsProvider.future);
  return all.where((e) => e.patientId == patientId).toList();
});

/// Active labor or reduced-fetal-movement alerts surfaced in TriageQueueView.
final fetalLaborTriageAlertsProvider =
    Provider<List<FetalKickContractionLog>>((ref) {
  final all = ref.watch(allKickContractionLogsProvider).valueOrNull ?? const [];
  return all
      .where(
        (log) =>
            log.reducedMovementAlert ||
            log.laborStageInference == LaborStageInference.activeLabor,
      )
      .toList();
});

final dispatchedLaborAlertIdsProvider = StateProvider<Set<String>>((ref) => const {});

class LaborRoomAlertDispatcher {
  final Ref _ref;
  LaborRoomAlertDispatcher(this._ref);

  Future<bool> dispatchAmbulanceAndLaborRoom({
    required FetalKickContractionLog log,
    required String patientName,
    required String phcCenter,
    required String ashaWorkerName,
    String? fcmToken,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    final intervalMin = (log.avgContractionIntervalSec / 60.0).toStringAsFixed(1);
    final note =
        'Ambulance & PHC Labor Room Alert for $patientName: ${log.laborStageInference.displayLabel} '
        '(Contractions every $intervalMin min, ${log.kicksPerHour.toStringAsFixed(1)} kicks/hr).';

    await supabase.dispatchUrgentFetalOrder(
      orderCode: 'AMBULANCE_PHC_LABOR_ROOM_ALERT',
      patientId: log.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      notes: note,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: log.patientId,
      payload: {
        'type': 'ambulance_labor_room_alert',
        'log_id': log.id,
        'labor_stage': log.laborStageInference.wireValue,
        'instruction': note,
        'dispatched_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: fcmToken,
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '$patientName & $ashaWorkerName',
      title: 'Ambulance & PHC Labor Room Alert',
      body: note,
    );

    final existing = _ref.read(dispatchedLaborAlertIdsProvider);
    _ref.read(dispatchedLaborAlertIdsProvider.notifier).state = {
      ...existing,
      log.id,
    };
    return true;
  }
}

final laborRoomAlertDispatcherProvider = Provider<LaborRoomAlertDispatcher>((ref) {
  return LaborRoomAlertDispatcher(ref);
});
