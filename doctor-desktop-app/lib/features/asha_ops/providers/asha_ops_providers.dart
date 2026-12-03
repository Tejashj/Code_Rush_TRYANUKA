import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

class AshaFieldVisitsNotifier
    extends StateNotifier<AsyncValue<List<AshaFieldVisitLog>>> {
  final Ref _ref;
  StreamSubscription<AshaFieldVisitLog>? _sub;

  AshaFieldVisitsNotifier(this._ref) : super(const AsyncValue.loading()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await refresh();
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    _sub = supabase.liveAshaFieldVisitsStream.listen((visit) {
      final current = List<AshaFieldVisitLog>.from(state.valueOrNull ?? const []);
      current.insert(0, visit);
      state = AsyncValue.data(current);
    });
  }

  Future<void> refresh() async {
    try {
      final supabase = _ref.read(supabaseDesktopServiceProvider);
      final remote = await supabase.fetchAshaFieldVisits();
      final list = remote.isNotEmpty ? remote : DemoClinicalSeed.ashaFieldVisits();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendPriorityHomeVisitTask({
    required String ashaWorkerId,
    required String ashaWorkerName,
    required String patientId,
    required String patientName,
    required String village,
    required String phcCenter,
    required String taskInstructions,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    await supabase.dispatchUrgentFetalOrder(
      orderCode: 'ASHA_PRIORITY_HOME_VISIT_TASK',
      patientId: patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      notes: 'Priority Visit for $ashaWorkerName ($patientName): $taskInstructions',
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: phcCenter,
      patientId: patientId,
      payload: {
        'type': 'asha_priority_home_visit',
        'asha_worker_id': ashaWorkerId,
        'asha_worker_name': ashaWorkerName,
        'task': taskInstructions,
        'dispatched_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      topic: 'phc_${phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: ashaWorkerName,
      title: 'Priority Home-Visit Task: $patientName',
      body: taskInstructions,
    );

    final newLog = AshaFieldVisitLog(
      id: 'task-${DateTime.now().millisecondsSinceEpoch}',
      ashaWorkerId: ashaWorkerId,
      ashaWorkerName: ashaWorkerName,
      patientId: patientId,
      patientName: patientName,
      village: village,
      visitedAt: DateTime.now().toUtc(),
      syncTransport: AshaSyncTransport.supabaseDirect,
      completedScreenings: const ['Priority Task Dispatched'],
      doctorInstructionAcked: false,
      notes: taskInstructions,
    );

    final current = List<AshaFieldVisitLog>.from(state.valueOrNull ?? const []);
    state = AsyncValue.data([newLog, ...current]);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final ashaFieldVisitsProvider = StateNotifierProvider<AshaFieldVisitsNotifier,
    AsyncValue<List<AshaFieldVisitLog>>>((ref) {
  return AshaFieldVisitsNotifier(ref);
});
