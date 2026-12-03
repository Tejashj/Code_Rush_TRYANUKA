import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';

final pttRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) => table == ChiguruSchema.cufflessPttLogsTable,
  );
});

final selectedPatientPttLogsProvider =
    FutureProvider<List<CufflessPttReading>>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(pttRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchCufflessPttLogs(patientId: patientId);
  if (remote.isNotEmpty) return remote;

  final demo = DemoClinicalSeed.cufflessPttLogsByPatient();
  return demo[patientId] ?? const [];
});
