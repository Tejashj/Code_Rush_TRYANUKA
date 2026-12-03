import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/firebase_options.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Dual-channel Firebase service handling:
/// 1. FCM push token registration for Mother & ASHA alerts.
/// 2. Cloud Firestore (`live_alerts`, `dispatch_acks`, `esp32_telemetry`,
///    `doctor_instructions`) for instant P0/P1 emergency fan-out, ESP32
///    telemetry streaming, and doctor dispatch acknowledgements.
class FirebaseSyncService implements IRealtimeAlertBroadcaster {
  static final FirebaseSyncService instance = FirebaseSyncService._();
  FirebaseSyncService._();

  static const String liveAlertsCollection = 'live_alerts';
  static const String dispatchAcksCollection = 'dispatch_acks';
  static const String esp32TelemetryCollection = 'esp32_telemetry';
  static const String doctorInstructionsCollection = 'doctor_instructions';

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      FirebaseFirestore.instance;
      _isInitialized = true;
      debugPrint('FirebaseSyncService (Cloud Firestore) initialized.');
    } catch (e) {
      debugPrint('FirebaseSyncService running in fallback mode: $e');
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

      await FirebaseFirestore.instance
          .collection(ChiguruSchema.fcmTokensRoot)
          .doc(userId)
          .set({
        'token': token,
        'role': role,
        if (district != null) 'district': district,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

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
    await SupabaseClinicalSyncService.instance.syncMedMeshAlert(packet);

    if (!_isInitialized) return;
    try {
      await FirebaseFirestore.instance
          .collection(liveAlertsCollection)
          .doc(packet.alertId)
          .set({
        ...packet.toJson(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('Broadcasted live alert to Firestore live_alerts/${packet.alertId}');
    } catch (e) {
      debugPrint('Firestore live_alerts broadcast error: $e');
    }
  }

  /// Watches live P0/P1 alerts from Firestore `live_alerts` collection.
  Stream<List<MedMeshEmergencyPacket>> watchLiveAlerts({String? district}) {
    if (!_isInitialized) {
      return Stream.value(const []);
    }
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection(liveAlertsCollection)
          .orderBy('timestamp', descending: true)
          .limit(25);
      if (district != null && district.trim().isNotEmpty) {
        query = query.where('district', isEqualTo: district);
      }
      return query.snapshots().map(
            (snap) => snap.docs
                .map((d) => MedMeshEmergencyPacket.fromJson(d.data()))
                .toList(),
          );
    } catch (e) {
      debugPrint('Firestore watchLiveAlerts error: $e');
      return Stream.value(const []);
    }
  }

  /// Streams ESP32 telemetry frames to Firestore `esp32_telemetry`.
  Future<void> streamEsp32Telemetry({
    required String patientId,
    required Map<String, dynamic> telemetryPayload,
  }) async {
    if (!_isInitialized) return;
    try {
      await FirebaseFirestore.instance
          .collection(esp32TelemetryCollection)
          .doc(patientId)
          .set({
        ...telemetryPayload,
        'patient_id': patientId,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore esp32_telemetry stream error: $e');
    }
  }

  /// Writes a doctor/ASHA dispatch acknowledgement to Firestore `dispatch_acks`.
  Future<void> acknowledgeDispatch({
    required String dispatchId,
    required String patientId,
    required String acknowledgedBy,
    String status = 'acknowledged',
    String? notes,
  }) async {
    if (!_isInitialized) return;
    try {
      await FirebaseFirestore.instance
          .collection(dispatchAcksCollection)
          .doc(dispatchId)
          .set({
        'dispatch_id': dispatchId,
        'patient_id': patientId,
        'acknowledged_by': acknowledgedBy,
        'status': status,
        if (notes != null) 'notes': notes,
        'acknowledged_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore dispatch_acks write error: $e');
    }
  }

  /// Watches doctor dispatch acknowledgements from Firestore `dispatch_acks`.
  Stream<List<Map<String, dynamic>>> watchDispatchAcks(String patientId) {
    if (!_isInitialized) {
      return Stream.value(const []);
    }
    try {
      return FirebaseFirestore.instance
          .collection(dispatchAcksCollection)
          .where('patient_id', isEqualTo: patientId)
          .snapshots()
          .map((snap) => snap.docs.map((d) => d.data()).toList());
    } catch (e) {
      debugPrint('Firestore watchDispatchAcks error: $e');
      return Stream.value(const []);
    }
  }

  /// Watches live doctor SBAR/MNT/referral instructions written to Firestore
  /// `doctor_instructions/{district}_{patientId}` by `doctor-desktop-app`.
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
      return FirebaseFirestore.instance
          .collection(doctorInstructionsCollection)
          .doc('${safeDistrict}_$safePatient')
          .snapshots()
          .map((doc) => doc.data());
    } catch (e) {
      debugPrint('Firestore watchDoctorInstruction error: $e');
      return Stream.value(null);
    }
  }
}
