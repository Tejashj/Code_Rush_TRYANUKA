import 'dart:async';
import 'dart:convert';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:dio/dio.dart';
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
  StreamSubscription<String>? _sseSubscription;
  Timer? _reconnectTimer;
  bool _disposed = false;
  int _retryAttempt = 0;

  final _alertsController = StreamController<List<MedMeshEmergencyPacket>>.broadcast();
  final _stateController = StreamController<BridgeConnectionState>.broadcast();
  final _dispatchLogController = StreamController<FcmDispatchResult>.broadcast();

  final List<FcmDispatchResult> _recentDispatches = [];

  FirebaseDesktopBridge({http.Client? httpClient, Dio? dio})
      : _httpClient = httpClient ?? http.Client(),
        _dio = dio ?? Dio();

  BridgeConnectionState get state => _state;
  Stream<List<MedMeshEmergencyPacket>> get liveAlertsStream => _alertsController.stream;
  Stream<BridgeConnectionState> get stateStream => _stateController.stream;
  Stream<FcmDispatchResult> get dispatchLogStream => _dispatchLogController.stream;
  List<FcmDispatchResult> get recentDispatches => List.unmodifiable(_recentDispatches);

  /// Starts listening to `/live_alerts.json` via Firebase RTDB Server-Sent Events.
  Future<void> startListening() async {
    if (_disposed) return;
    if (!EnvConfig.hasFirebaseRtdbConfig) {
      _setState(BridgeConnectionState.simulatedDemo);
      return;
    }

    await _connectSse();
  }

  Future<void> _connectSse() async {
    if (_disposed) return;
    _setState(BridgeConnectionState.connecting);

    final baseUrl = EnvConfig.firebaseRtdbUrl.replaceAll(RegExp(r'/+$'), '');
    final authQuery = EnvConfig.firebaseAuthToken.isNotEmpty
        ? '?auth=${Uri.encodeQueryComponent(EnvConfig.firebaseAuthToken)}'
        : '';
    final uri = Uri.parse('$baseUrl/${ChiguruSchema.liveAlertsRoot}.json$authQuery');

    try {
      final request = http.Request('GET', uri)
        ..headers['Accept'] = 'text/event-stream'
        ..headers['Cache-Control'] = 'no-cache';

      final response = await _httpClient.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpExceptionWithStatus(response.statusCode, 'RTDB SSE status ${response.statusCode}');
      }

      _retryAttempt = 0;
      _setState(BridgeConnectionState.streaming);

      String currentEvent = 'message';
      final dataBuffer = StringBuffer();

      _sseSubscription?.cancel();
      _sseSubscription = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
        (line) {
          if (line.isEmpty) {
            if (dataBuffer.isNotEmpty) {
              final packets = parseSsePayload(
                eventName: currentEvent,
                rawData: dataBuffer.toString().trim(),
              );
              if (packets.isNotEmpty && !_alertsController.isClosed) {
                _alertsController.add(packets);
              }
              dataBuffer.clear();
            }
            currentEvent = 'message';
          } else if (line.startsWith('event:')) {
            currentEvent = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            dataBuffer.writeln(line.substring(5).trim());
          }
        },
        onError: (Object error) {
          debugPrint('Firebase RTDB SSE error: $error');
          _scheduleReconnect();
        },
        onDone: () {
          if (!_disposed) {
            _scheduleReconnect();
          }
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('Firebase RTDB SSE connection failed: $e');
      _setState(BridgeConnectionState.error);
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || !EnvConfig.hasFirebaseRtdbConfig) return;
    _reconnectTimer?.cancel();
    final delaySec = (1 << _retryAttempt).clamp(2, 30);
    _retryAttempt = (_retryAttempt + 1).clamp(0, 5);
    _reconnectTimer = Timer(Duration(seconds: delaySec), _connectSse);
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

  /// Writes a doctor's SBAR instruction payload to Firebase Realtime Database
  /// (`/doctor_instructions/{district}/{patientId}.json`) so ASHA workers in
  /// `maternal-app-patient` see clinician orders immediately.
  Future<bool> writeDoctorInstructionToRtdb({
    required String district,
    required String patientId,
    required Map<String, dynamic> payload,
  }) async {
    if (!EnvConfig.hasFirebaseRtdbConfig) {
      return false;
    }
    final baseUrl = EnvConfig.firebaseRtdbUrl.replaceAll(RegExp(r'/+$'), '');
    final safeDistrict =
        district.trim().isEmpty ? 'default_district' : district.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final safePatient = patientId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
    final authQuery = EnvConfig.firebaseAuthToken.isNotEmpty
        ? '?auth=${Uri.encodeQueryComponent(EnvConfig.firebaseAuthToken)}'
        : '';
    final uri = '$baseUrl/doctor_instructions/$safeDistrict/$safePatient.json$authQuery';

    try {
      await _dio.put<dynamic>(uri, data: payload);
      return true;
    } catch (e) {
      debugPrint('writeDoctorInstructionToRtdb error: $e');
      return false;
    }
  }

  /// Publishes an urgent referral/ambulance dispatch event to `/live_alerts/{district}/{patientId}.json`.
  Future<bool> publishLiveAlertToRtdb({
    required String district,
    required String patientId,
    required Map<String, dynamic> payload,
  }) async {
    if (!EnvConfig.hasFirebaseRtdbConfig) {
      return false;
    }
    final baseUrl = EnvConfig.firebaseRtdbUrl.replaceAll(RegExp(r'/+$'), '');
    final path = ChiguruSchema.liveAlertPath(district: district, patientId: patientId);
    final authQuery = EnvConfig.firebaseAuthToken.isNotEmpty
        ? '?auth=${Uri.encodeQueryComponent(EnvConfig.firebaseAuthToken)}'
        : '';
    final uri = '$baseUrl/$path.json$authQuery';

    try {
      await _dio.put<dynamic>(uri, data: payload);
      return true;
    } catch (e) {
      debugPrint('publishLiveAlertToRtdb error: $e');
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
    _reconnectTimer?.cancel();
    _sseSubscription?.cancel();
    _httpClient.close();
    _alertsController.close();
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
