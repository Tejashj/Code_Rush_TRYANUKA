import 'dart:async';
import 'dart:convert';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';

enum BridgeConnectionState {
  disconnected,
  connecting,
  streaming,
  simulatedDemo,
  error,
}

class FcmDispatchResult {
  final bool success;
  final bool simulated;
  final String targetLabel;
  final String title;
  final String body;
  final String? messageId;
  final String? error;
  final DateTime dispatchedAt;

  const FcmDispatchResult({
    required this.success,
    required this.simulated,
    required this.targetLabel,
    required this.title,
    required this.body,
    this.messageId,
    this.error,
    required this.dispatchedAt,
  });
}

/// Desktop-safe Firebase Realtime Database (REST + SSE) and FCM HTTP v1 bridge.
///
/// Avoids C++ Windows/Linux native Firebase SDK build failures while maintaining
/// full real-time parity with the Mother & ASHA mobile app's `/live_alerts` node
/// and push notification pipeline.
class FirebaseDesktopBridge {
  final http.Client _httpClient;
  final Dio _dio;

  BridgeConnectionState _state = BridgeConnectionState.disconnected;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _firestoreAlertsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _firestoreTelemetrySub;
  final FirebaseFirestore? _firestoreOverride;
  bool _disposed = false;

  final _alertsController = StreamController<List<MedMeshEmergencyPacket>>.broadcast();
  final _telemetryController = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _stateController = StreamController<BridgeConnectionState>.broadcast();
  final _dispatchLogController = StreamController<FcmDispatchResult>.broadcast();

  final List<FcmDispatchResult> _recentDispatches = [];

  FirebaseDesktopBridge({
    http.Client? httpClient,
    Dio? dio,
    FirebaseFirestore? firestore,
  })  : _httpClient = httpClient ?? http.Client(),
        _dio = dio ?? Dio(),
        _firestoreOverride = firestore;

  FirebaseFirestore? get _firestore {
    if (_firestoreOverride != null) return _firestoreOverride;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  BridgeConnectionState get state => _state;
  Stream<List<MedMeshEmergencyPacket>> get liveAlertsStream => _alertsController.stream;
  Stream<List<Map<String, dynamic>>> get esp32TelemetryStream => _telemetryController.stream;
  Stream<BridgeConnectionState> get stateStream => _stateController.stream;
  Stream<FcmDispatchResult> get dispatchLogStream => _dispatchLogController.stream;
  List<FcmDispatchResult> get recentDispatches => List.unmodifiable(_recentDispatches);

  /// Starts listening to Cloud Firestore `live_alerts` and `esp32_telemetry`
  /// collections for sub-second P0 SOS alerts and wearable streams.
  Future<void> startListening() async {
    if (_disposed) return;
    final firestore = _firestore;
    if (firestore == null) {
      _setState(BridgeConnectionState.simulatedDemo);
      return;
    }

    _setState(BridgeConnectionState.connecting);
    try {
      await _firestoreAlertsSub?.cancel();
      _firestoreAlertsSub = firestore
          .collection('live_alerts')
          .snapshots()
          .listen(
        (snapshot) {
          final packets = <MedMeshEmergencyPacket>[];
          for (final doc in snapshot.docs) {
            final data = Map<String, dynamic>.from(doc.data());
            data['alert_id'] ??= doc.id;
            if (_looksLikePacket(data)) {
              try {
                packets.add(MedMeshEmergencyPacket.fromJson(data));
              } catch (e) {
                debugPrint('Firestore live_alerts parse skipped (${doc.id}): $e');
              }
            }
          }
          if (!_alertsController.isClosed) {
            _alertsController.add(packets);
          }
          if (_state != BridgeConnectionState.streaming) {
            _setState(BridgeConnectionState.streaming);
          }
        },
        onError: (Object error) {
          debugPrint('Firestore live_alerts listener error: $error');
          _setState(BridgeConnectionState.error);
        },
      );

      await _firestoreTelemetrySub?.cancel();
      _firestoreTelemetrySub = firestore
          .collection('esp32_telemetry')
          .snapshots()
          .listen(
        (snapshot) {
          final rows = snapshot.docs
              .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
              .toList();
          if (!_telemetryController.isClosed) {
            _telemetryController.add(rows);
          }
        },
        onError: (Object error) {
          debugPrint('Firestore esp32_telemetry listener error: $error');
        },
      );

      _setState(BridgeConnectionState.streaming);
    } catch (e) {
      debugPrint('Cloud Firestore startListening error: $e');
      _setState(BridgeConnectionState.error);
    }
  }

  /// Parses a Firebase RTDB SSE frame (`put` or `patch`) into one or more
  /// [MedMeshEmergencyPacket] items. Supports both root snapshot maps
  /// (`/{district}/{patientId}`) and direct packet patches.
  static List<MedMeshEmergencyPacket> parseSsePayload({
    required String eventName,
    required String rawData,
  }) {
    if (eventName == 'keep-alive' || rawData.isEmpty || rawData == 'null') {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawData);
      if (decoded is! Map<String, dynamic>) return const [];

      final payloadData = decoded.containsKey('data') ? decoded['data'] : decoded;
      if (payloadData == null || payloadData is! Map) return const [];

      final map = Map<String, dynamic>.from(payloadData);
      if (_looksLikePacket(map)) {
        return [MedMeshEmergencyPacket.fromJson(map)];
      }

      final packets = <MedMeshEmergencyPacket>[];
      void collectPackets(Map<String, dynamic> node, {String? districtHint}) {
        for (final entry in node.entries) {
          final value = entry.value;
          if (value is! Map) continue;
          final child = Map<String, dynamic>.from(value);
          if (_looksLikePacket(child)) {
            if (districtHint != null && child['district'] == null) {
              child['district'] = districtHint;
            }
            packets.add(MedMeshEmergencyPacket.fromJson(child));
          } else {
            collectPackets(child, districtHint: entry.key);
          }
        }
      }

      collectPackets(map);
      return packets;
    } catch (_) {
      return const [];
    }
  }

  static bool _looksLikePacket(Map<String, dynamic> map) {
    return map.containsKey('alert_id') ||
        map.containsKey('alertId') ||
        (map.containsKey('patient_id') && map.containsKey('risk_score'));
  }

  /// Sends an FCM HTTP v1 notification back to a Mother or ASHA device token
  /// (or district/patient topic). If FCM credentials are not configured in `.env`,
  /// logs a deterministic simulated dispatch for offline clinic demos.
  Future<FcmDispatchResult> sendFcmNotification({
    String? deviceToken,
    String? topic,
    required String targetLabel,
    required String title,
    required String body,
    Map<String, String> data = const {},
  }) async {
    final now = DateTime.now().toUtc();

    if (!EnvConfig.hasFcmConfig ||
        ((deviceToken == null || deviceToken.isEmpty) &&
            (topic == null || topic.isEmpty))) {
      final simulated = FcmDispatchResult(
        success: true,
        simulated: true,
        targetLabel: targetLabel,
        title: title,
        body: body,
        messageId: 'sim-fcm-${now.millisecondsSinceEpoch}',
        dispatchedAt: now,
      );
      _recordDispatch(simulated);
      return simulated;
    }

    final url =
        'https://fcm.googleapis.com/v1/projects/${EnvConfig.firebaseProjectId}/messages:send';
    final messagePayload = <String, dynamic>{
      if (deviceToken != null && deviceToken.isNotEmpty)
        'token': deviceToken
      else if (topic != null && topic.isNotEmpty)
        'topic': topic,
      'notification': {
        'title': title,
        'body': body,
      },
      'data': data,
      'android': {
        'priority': 'HIGH',
        'notification': {
          'channel_id': 'chiguru_emergency_alerts',
        },
      },
    };

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: {'message': messagePayload},
        options: Options(
          headers: {
            'Authorization': 'Bearer ${EnvConfig.fcmAccessToken}',
            'Content-Type': 'application/json',
          },
        ),
      );
      final result = FcmDispatchResult(
        success: true,
        simulated: false,
        targetLabel: targetLabel,
        title: title,
        body: body,
        messageId: response.data?['name']?.toString(),
        dispatchedAt: now,
      );
      _recordDispatch(result);
      return result;
    } catch (e) {
      final failed = FcmDispatchResult(
        success: false,
        simulated: false,
        targetLabel: targetLabel,
        title: title,
        body: body,
        error: e.toString(),
        dispatchedAt: now,
      );
      _recordDispatch(failed);
      return failed;
    }
  }

  void _recordDispatch(FcmDispatchResult result) {
    _recentDispatches.insert(0, result);
    if (_recentDispatches.length > 25) {
      _recentDispatches.removeLast();
    }
    if (!_dispatchLogController.isClosed) {
      _dispatchLogController.add(result);
    }
  }

  /// Writes a doctor referral/dispatch acknowledgement to Cloud Firestore `dispatch_acks`.
  Future<bool> writeDispatchAck({
    required String district,
    required String patientId,
    required Map<String, dynamic> payload,
  }) async {
    final firestore = _firestore;
    if (firestore == null) return false;
    final safeDistrict = district.trim().isEmpty
        ? 'default_district'
        : district.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final safePatient = patientId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final docId = '${safeDistrict}_$safePatient';

    try {
      await firestore.collection('dispatch_acks').doc(docId).set(
            <String, dynamic>{
              ...payload,
              'district': district,
              'patient_id': patientId,
              'updated_at': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
      return true;
    } catch (e) {
      debugPrint('Firestore writeDispatchAck error: $e');
      return false;
    }
  }

  /// Writes a doctor's SBAR instruction payload to Cloud Firestore (`doctor_instructions`
  /// and `dispatch_acks`) so ASHA workers in `maternal-app-patient` see clinician orders immediately.
  Future<bool> writeDoctorInstructionToRtdb({
    required String district,
    required String patientId,
    required Map<String, dynamic> payload,
  }) async {
    final firestore = _firestore;
    if (firestore == null) return false;
    final safeDistrict = district.trim().isEmpty
        ? 'default_district'
        : district.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final safePatient = patientId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final docId = '${safeDistrict}_$safePatient';

    try {
      await firestore.collection('doctor_instructions').doc(docId).set(
            <String, dynamic>{
              ...payload,
              'district': district,
              'patient_id': patientId,
              'updated_at': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
      await writeDispatchAck(
        district: district,
        patientId: patientId,
        payload: payload,
      );
      return true;
    } catch (e) {
      debugPrint('Firestore writeDoctorInstruction error: $e');
      return false;
    }
  }

  /// Publishes an urgent referral/ambulance dispatch event to Cloud Firestore
  /// `live_alerts` and `dispatch_acks`.
  Future<bool> publishLiveAlertToRtdb({
    required String district,
    required String patientId,
    required Map<String, dynamic> payload,
  }) async {
    final firestore = _firestore;
    if (firestore == null) return false;
    final safeDistrict = district.trim().isEmpty
        ? 'default_district'
        : district.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final safePatient = patientId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final docId = '${safeDistrict}_$safePatient';

    try {
      await firestore.collection('live_alerts').doc(docId).set(
            <String, dynamic>{
              ...payload,
              'district': district,
              'patient_id': patientId,
              'updated_at': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
      await writeDispatchAck(
        district: district,
        patientId: patientId,
        payload: payload,
      );
      return true;
    } catch (e) {
      debugPrint('Firestore publishLiveAlert error: $e');
      return false;
    }
  }

  void _setState(BridgeConnectionState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void dispose() {
    _disposed = true;
    _firestoreAlertsSub?.cancel();
    _firestoreTelemetrySub?.cancel();
    _httpClient.close();
    _alertsController.close();
    _telemetryController.close();
    _stateController.close();
    _dispatchLogController.close();
  }
}

class HttpExceptionWithStatus implements Exception {
  final int statusCode;
  final String message;
  const HttpExceptionWithStatus(this.statusCode, this.message);

  @override
  String toString() => 'HttpExceptionWithStatus($statusCode): $message';
}
