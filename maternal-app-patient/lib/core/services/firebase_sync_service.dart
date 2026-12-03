import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Dual-channel Firebase service handling:
/// 1. FCM push token registration for Mother & ASHA alerts.
/// 2. Instant P0/P1 emergency SOS broadcasting to Firebase Realtime Database
///    at `/live_alerts/{district}/{patientId}` alongside Supabase persistence.
class FirebaseSyncService implements IRealtimeAlertBroadcaster {
  static final FirebaseSyncService instance = FirebaseSyncService._();
  FirebaseSyncService._();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isInitialized = true;
      debugPrint('FirebaseSyncService initialized.');
    } catch (e) {
      // Safe fallback when google-services.json / FirebaseOptions are absent in dev.
      debugPrint('FirebaseSyncService running in unconfigured fallback mode: $e');
      _isInitialized = false;
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String userId,
    required String role,
    String? district,
  }) async {
    if (!_isInitialized) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;

      // 1. Write to Firebase RTDB for real-time dispatchers
      final ref = FirebaseDatabase.instance
          .ref('${ChiguruSchema.fcmTokensRoot}/$userId');
      await ref.set({
        'token': token,
        'role': role,
        if (district != null) 'district': district,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

      // 2. Mirror token on unified Supabase `profiles` table if available
      final client = SupabaseService.clientOrNull;
      if (client != null) {
        await client.from(ChiguruSchema.profilesTable).update({
          'fcm_token': token,
        }).eq('id', userId);
      }
    } catch (e) {
      debugPrint('FirebaseSyncService token registration skipped: $e');
    }
  }

  @override
  Future<void> broadcastLiveAlert(MedMeshEmergencyPacket packet) async {
    // Always attempt Supabase persistence in parallel
    await SupabaseClinicalSyncService.instance.syncMedMeshAlert(packet);

    if (!_isInitialized) return;
    try {
      final path = ChiguruSchema.liveAlertPath(
        district: packet.district ?? 'malnad',
        patientId: packet.patientId,
      );
      await FirebaseDatabase.instance.ref(path).set(packet.toJson());
      debugPrint('Broadcasted live alert to RTDB path: $path');
    } catch (e) {
      debugPrint('Firebase RTDB broadcast error: $e');
    }
  }

  /// Watches live doctor SBAR/MNT/referral instructions written to
  /// `/doctor_instructions/{district}/{patientId}` by `doctor-desktop-app`.
  Stream<Map<String, dynamic>?> watchDoctorInstruction({
    required String district,
    required String patientId,
  }) {
    if (!_isInitialized) {
      return Stream.value(null);
    }
    final safeDistrict = district.trim().isEmpty
        ? 'default_district'
        : district.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final safePatient = patientId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    try {
      return FirebaseDatabase.instance
          .ref('doctor_instructions/$safeDistrict/$safePatient')
          .onValue
          .map((event) {
        final raw = event.snapshot.value;
        if (raw is Map) {
          return raw.map((k, v) => MapEntry(k.toString(), v));
        }
        return null;
      });
    } catch (e) {
      debugPrint('Firebase watchDoctorInstruction error: $e');
      return Stream.value(null);
    }
  }
}
