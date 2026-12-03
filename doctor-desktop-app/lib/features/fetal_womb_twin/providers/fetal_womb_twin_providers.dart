import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

final fetalWombRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.fetalWombTwinsTable,
  );
});

final selectedPatientFetalWombTimelineProvider =
    FutureProvider<List<FetalWombTwinSnapshot>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(fetalWombRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchFetalWombTwinSnapshots(patientId: patientId);
  if (remote.isNotEmpty) {
    return remote;
  }
  final demo = DemoClinicalSeed.fetalWombTwinSnapshotsByPatient();
  return demo[patientId] ?? demo.values.first;
});

/// INTERGROWTH-21st / Hadlock Estimated Fetal Weight (EFW) reference curves.
abstract final class HadlockReference {
  static double efw50thGrams(int week) {
    final w = week.clamp(12, 40);
    // Smooth clinical Hadlock-aligned curve from 58g (12w) to 3500g (40w)
    const anchors = <int, double>{
      12: 58,
      16: 146,
      20: 331,
      24: 670,
      28: 1210,
      30: 1550,
      31: 1730,
      32: 1920,
      34: 2350,
      35: 2580,
      37: 3020,
      38: 3220,
      40: 3550,
    };
    if (anchors.containsKey(w)) return anchors[w]!;
    final keys = anchors.keys.toList()..sort();
    for (var i = 0; i < keys.length - 1; i++) {
      final w0 = keys[i];
      final w1 = keys[i + 1];
      if (w >= w0 && w <= w1) {
        final t = (w - w0) / (w1 - w0);
        return anchors[w0]! + t * (anchors[w1]! - anchors[w0]!);
      }
    }
    return 1500;
  }

  static double efw10thGrams(int week) => efw50thGrams(week) * 0.78;
  static double efw90thGrams(int week) => efw50thGrams(week) * 1.24;
}
