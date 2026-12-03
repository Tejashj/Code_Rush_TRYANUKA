import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/alarm_chime_service.dart';
import '../services/desktop_device_identity_service.dart';
import '../services/firebase_desktop_bridge.dart';
import '../services/supabase_desktop_service.dart';

final supabaseDesktopServiceProvider = Provider<SupabaseDesktopService>((ref) {
  final service = SupabaseDesktopService();
  ref.onDispose(service.dispose);
  return service;
});

final firebaseDesktopBridgeProvider = Provider<FirebaseDesktopBridge>((ref) {
  final bridge = FirebaseDesktopBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
});

final alarmChimeServiceProvider = Provider<AlarmChimeService>((ref) {
  final service = AlarmChimeService();
  ref.onDispose(service.dispose);
  return service;
});

final deviceIdentityServiceProvider = Provider<DesktopDeviceIdentityService>((ref) {
  return DesktopDeviceIdentityService();
});

final cloudSyncModeProvider = StreamProvider<CloudSyncMode>((ref) async* {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  yield supabase.mode;
  yield* supabase.syncModeStream;
});

final firebaseBridgeStateProvider = StreamProvider<BridgeConnectionState>((ref) async* {
  final bridge = ref.watch(firebaseDesktopBridgeProvider);
  yield bridge.state;
  yield* bridge.stateStream;
});

final fcmDispatchHistoryProvider = StreamProvider<List<FcmDispatchResult>>((ref) async* {
  final bridge = ref.watch(firebaseDesktopBridgeProvider);
  yield bridge.recentDispatches;
  await for (final _ in bridge.dispatchLogStream) {
    yield bridge.recentDispatches;
  }
});

/// 0: Triage Queue, 1: Cohort Registry, 2: Patient Inspector, 3: MedMesh Gateway
final activeNavigationIndexProvider = StateProvider<int>((ref) => 0);

/// Currently selected mother ID for the split-pane Patient Deep-Dive Inspector.
final selectedPatientIdProvider = StateProvider<String>((ref) => 'pat-kavitha');

/// Active clinician session profile ID on the desktop workstation.
final activeDoctorIdProvider = StateProvider<String>((ref) => 'doc-ananya');

/// Controls whether the audible P0 chime is muted on this workstation.
final alarmMutedProvider = StateProvider<bool>((ref) => false);
