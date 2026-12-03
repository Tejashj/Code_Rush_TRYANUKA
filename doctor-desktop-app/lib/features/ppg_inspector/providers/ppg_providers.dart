import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../inspector/providers/inspector_providers.dart';

final cameraPpgRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.cameraPpgLogsTable,
  );
});

final selectedPatientCameraPpgProvider =
    FutureProvider<List<CameraPpgReading>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(cameraPpgRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchCameraPpgLogs(patientId: patientId);
  if (remote.isNotEmpty) return remote;

  final demo = DemoClinicalSeed.cameraPpgReadingsByPatient();
  return demo[patientId] ?? const [];
});

final verifiedCameraPpgIdsProvider = StateProvider<Set<String>>((ref) => const {});

class CameraPpgPromotionService {
  final Ref _ref;
  CameraPpgPromotionService(this._ref);

  Future<bool> verifyAndPromote({
    required CameraPpgReading reading,
    required double gestationalWeek,
  }) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final doctorId = _ref.read(activeDoctorIdProvider);

    await supabase.promoteCameraPpgToVitals(
      reading: reading,
      gestationalWeek: gestationalWeek,
      doctorId: doctorId,
    );

    final existing = _ref.read(verifiedCameraPpgIdsProvider);
    _ref.read(verifiedCameraPpgIdsProvider.notifier).state = {
      ...existing,
      reading.id,
    };
    _ref.invalidate(selectedPatientClinicalBundleProvider);
    return true;
  }
}

final cameraPpgPromotionProvider = Provider<CameraPpgPromotionService>((ref) {
  return CameraPpgPromotionService(ref);
});
