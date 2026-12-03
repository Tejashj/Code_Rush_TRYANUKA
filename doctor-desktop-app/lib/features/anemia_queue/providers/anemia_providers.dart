import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/services/firebase_desktop_bridge.dart';
import '../../../core/services/supabase_desktop_service.dart';
import '../models/anemia_referral_item.dart';

class AnemiaQueueNotifier extends StateNotifier<AsyncValue<List<AnemiaReferralItem>>> {
  final SupabaseDesktopService _supabase;
  final FirebaseDesktopBridge _firebase;
  final Ref _ref;
  StreamSubscription<AnemiaScreeningResult>? _sub;
  final Map<String, MaternalProfile> _profiles = {};

  AnemiaQueueNotifier({
    required SupabaseDesktopService supabase,
    required FirebaseDesktopBridge firebase,
    required Ref ref,
  })  : _supabase = supabase,
        _firebase = firebase,
        _ref = ref,
        super(const AsyncValue.loading()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await refresh();
    _sub = _supabase.liveAnemiaScreeningsStream.listen((screening) {
      final current = List<AnemiaReferralItem>.from(state.valueOrNull ?? const []);
      final item = _enrich(screening);
      final idx = current.indexWhere((e) => e.screening.id == screening.id);
      if (idx >= 0) {
        current[idx] = item;
      } else {
        current.add(item);
      }
      current.sort((a, b) => a.screening.estimatedHbGdl.compareTo(b.screening.estimatedHbGdl));
      state = AsyncValue.data(current);
    });
  }

  Future<void> refresh() async {
    try {
      final remoteProfiles = await _supabase.fetchProfiles();
      for (final p in remoteProfiles) {
        _profiles[p.id] = p;
      }
      for (final p in DemoClinicalSeed.patients) {
        _profiles.putIfAbsent(p.id, () => p);
      }
      for (final a in DemoClinicalSeed.ashaWorkers) {
        _profiles.putIfAbsent(a.id, () => a);
      }

      final remote = await _supabase.fetchAnemiaScreenings();
      final screenings =
          remote.isNotEmpty ? remote : DemoClinicalSeed.anemiaScreenings();

      final items = screenings.map(_enrich).toList()
        ..sort((a, b) => a.screening.estimatedHbGdl.compareTo(b.screening.estimatedHbGdl));

      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  AnemiaReferralItem _enrich(AnemiaScreeningResult screening) {
    final patient = _profiles[screening.patientId];
    final asha = patient?.ashaWorkerId != null
        ? _profiles[patient!.ashaWorkerId!]
        : null;
    return AnemiaReferralItem(
      screening: screening,
      patientName: patient?.fullName ?? 'Mother (${screening.patientId})',
      phcCenter: patient?.district ?? 'Thirthahalli PHC',
      ashaWorkerName: asha?.fullName ?? 'Assigned ASHA',
      gestationalWeek: patient?.gestationalWeek ?? 30,
      fcmToken: patient?.fcmToken,
    );
  }

  Future<void> approveIronSucroseSlot(String screeningId) async {
    final current = List<AnemiaReferralItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((e) => e.screening.id == screeningId);
    if (idx < 0) return;

    final item = current[idx];
    final doctorId = _ref.read(activeDoctorIdProvider);
    final note =
        'Approved IV Iron Sucrose / Blood-Bank Slot for ${item.patientName} (Hb ${item.screening.estimatedHbGdl.toStringAsFixed(1)} g/dL, ${item.screening.anemiaTier.name}).';

    await _supabase.logAnemiaReferralOrder(
      screeningId: screeningId,
      patientId: item.screening.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      orderType: 'IRON_SUCROSE_SLOT_APPROVED',
      notes: note,
    );

    await _firebase.writeDoctorInstructionToRtdb(
      district: item.phcCenter,
      patientId: item.screening.patientId,
      payload: {
        'type': 'iron_sucrose_referral',
        'screening_id': screeningId,
        'hb_gdl': item.screening.estimatedHbGdl,
        'instruction': note,
        'approved_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await _firebase.sendFcmNotification(
      deviceToken: item.fcmToken,
      topic: 'phc_${item.phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '${item.patientName} & ${item.ashaWorkerName}',
      title: 'IV Iron Sucrose / Blood-Bank Slot Approved',
      body: note,
    );

    current[idx] = item.copyWith(ironSucroseApproved: true);
    state = AsyncValue.data(current);
  }

  Future<void> dispatchAshaFollowUp(String screeningId) async {
    final current = List<AnemiaReferralItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((e) => e.screening.id == screeningId);
    if (idx < 0) return;

    final item = current[idx];
    final doctorId = _ref.read(activeDoctorIdProvider);
    final note =
        'ASHA Follow-up: Repeat Hb check & IFA compliance counseling for ${item.patientName} (${item.screening.estimatedHbGdl.toStringAsFixed(1)} g/dL).';

    await _supabase.logAnemiaReferralOrder(
      screeningId: screeningId,
      patientId: item.screening.patientId,
      doctorId: doctorId,
      doctorName: 'PHC Medical Officer',
      orderType: 'ANEMIA_ASHA_FOLLOWUP',
      notes: note,
    );

    await _firebase.writeDoctorInstructionToRtdb(
      district: item.phcCenter,
      patientId: item.screening.patientId,
      payload: {
        'type': 'anemia_asha_followup',
        'screening_id': screeningId,
        'hb_gdl': item.screening.estimatedHbGdl,
        'instruction': note,
        'dispatched_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await _firebase.sendFcmNotification(
      deviceToken: item.fcmToken,
      topic: 'phc_${item.phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: item.ashaWorkerName,
      title: 'ASHA Anemia Follow-Up Order',
      body: note,
    );

    current[idx] = item.copyWith(ashaFollowUpDispatched: true);
    state = AsyncValue.data(current);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final anemiaQueueProvider =
    StateNotifierProvider<AnemiaQueueNotifier, AsyncValue<List<AnemiaReferralItem>>>(
  (ref) => AnemiaQueueNotifier(
    supabase: ref.watch(supabaseDesktopServiceProvider),
    firebase: ref.watch(firebaseDesktopBridgeProvider),
    ref: ref,
  ),
);

final anemiaTierFilterProvider = StateProvider<AnemiaTier?>((ref) => null);
final anemiaOnlyReferralProvider = StateProvider<bool>((ref) => false);

final filteredAnemiaQueueProvider =
    Provider<AsyncValue<List<AnemiaReferralItem>>>((ref) {
  final queueAsync = ref.watch(anemiaQueueProvider);
  final tierFilter = ref.watch(anemiaTierFilterProvider);
  final onlyReferral = ref.watch(anemiaOnlyReferralProvider);

  return queueAsync.whenData((items) {
    return items.where((item) {
      if (tierFilter != null && item.screening.anemiaTier != tierFilter) {
        return false;
      }
      if (onlyReferral && !item.screening.needsIronSucroseReferral) {
        return false;
      }
      return true;
    }).toList();
  });
});

final selectedPatientAnemiaProvider =
    Provider<List<AnemiaReferralItem>>((ref) {
  final patientId = ref.watch(selectedPatientIdProvider);
  final items = ref.watch(anemiaQueueProvider).valueOrNull ?? const [];
  return items.where((e) => e.screening.patientId == patientId).toList();
});
