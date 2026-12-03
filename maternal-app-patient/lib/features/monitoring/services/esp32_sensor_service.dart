import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum Esp32ConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Polls the ESP32 Dev Module (`GET http://192.168.4.1/data`) every 250 ms
/// over local Wi-Fi (`FSR-Monitor`) without internet dependency.
///
/// Guarantees:
/// - No duplicate polling timers
/// - No overlapping in-flight HTTP requests
/// - Exponential backoff on failure, immediate 250 ms recovery on success
/// - Never substitutes fake readings on error, timeout, or malformed JSON
/// - Tracks > 2s stale data and ESP32 uptime restarts
class Esp32SensorService extends ChangeNotifier {
  Esp32SensorService({
    http.Client? httpClient,
    Uri? endpointUri,
    this.pollInterval = defaultPollInterval,
    this.requestTimeout = defaultRequestTimeout,
    this.staleThreshold = defaultStaleThreshold,
    DateTime Function()? clock,
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        endpointUri = endpointUri ?? defaultEndpointUri,
        _clock = clock ?? (() => DateTime.now().toUtc());

  static final Uri defaultEndpointUri = Uri.parse('http://192.168.4.1/data');
  static const Duration defaultPollInterval = Duration(milliseconds: 250);
  static const Duration defaultRequestTimeout = Duration(milliseconds: 900);
  static const Duration defaultStaleThreshold = Duration(seconds: 2);

  final http.Client _httpClient;
  final bool _ownsClient;
  final Uri endpointUri;
  final Duration pollInterval;
  final Duration requestTimeout;
  final Duration staleThreshold;
  final DateTime Function() _clock;

  Timer? _timer;
  bool _isPolling = false;
  bool _inFlight = false;
  bool _disposed = false;
  int _consecutiveFailures = 0;

  Esp32ConnectionState _connectionState = Esp32ConnectionState.disconnected;
  SensorDataModel? _latestData;
  DateTime? _lastSuccessfulUpdateAt;
  String? _lastError;
  bool _esp32Restarted = false;

  Esp32ConnectionState get connectionState => _connectionState;
  SensorDataModel? get latestData => _latestData;
  DateTime? get lastSuccessfulUpdateAt => _lastSuccessfulUpdateAt;
  String? get lastError => _lastError;
  bool get isPolling => _isPolling;
  bool get esp32Restarted => _esp32Restarted;
  int get consecutiveFailures => _consecutiveFailures;

  bool get isConnected => _connectionState == Esp32ConnectionState.connected;

  /// True if we have had a successful packet before, and more than
  /// [staleThreshold] (2 seconds) has elapsed since the last valid update.
  bool get isStale {
    final last = _lastSuccessfulUpdateAt;
    if (last == null) return false;
    return _clock().difference(last) > staleThreshold;
  }

  /// Starts continuous 250 ms polling. Calling while already polling is a safe no-op.
  void startPolling() {
    if (_disposed || _isPolling) return;
    _isPolling = true;
    _consecutiveFailures = 0;
    _connectionState = Esp32ConnectionState.connecting;
    _lastError = null;
    notifyListeners();
    _scheduleNext(Duration.zero);
  }

  /// Stops polling and cancels any pending timer.
  void stopPolling() {
    _isPolling = false;
    _timer?.cancel();
    _timer = null;
    if (!_disposed && _connectionState != Esp32ConnectionState.disconnected) {
      _connectionState = Esp32ConnectionState.disconnected;
      notifyListeners();
    }
  }

  void _scheduleNext(Duration delay) {
    _timer?.cancel();
    if (!_isPolling || _disposed) return;
    _timer = Timer(delay, () async {
      await pollOnce();
      if (_isPolling && !_disposed) {
        final nextDelay = _consecutiveFailures == 0
            ? pollInterval
            : _backoffDuration(_consecutiveFailures);
        _scheduleNext(nextDelay);
      }
    });
  }

  Duration _backoffDuration(int failures) {
    final factor = math.min(1 << (failures - 1), 8); // 500ms .. 4000ms cap
    return Duration(milliseconds: 500 * factor);
  }

  /// Performs a single non-overlapping GET request to [endpointUri].
  @visibleForTesting
  Future<void> pollOnce() async {
    if (_inFlight || _disposed) return;
    _inFlight = true;
    try {
      final response =
          await _httpClient.get(endpointUri).timeout(requestTimeout);
      if (_disposed) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _recordFailure('HTTP ${response.statusCode} from ESP32');
        return;
      }

      final now = _clock();
      final parsed = SensorDataModel.tryParseJson(
        response.body,
        receivedAt: now,
      );
      if (parsed == null) {
        _recordFailure('Malformed JSON from ESP32');
        return;
      }

      final prev = _latestData;
      _esp32Restarted = prev != null && parsed.uptimeMs < prev.uptimeMs;
      _latestData = parsed;
      _lastSuccessfulUpdateAt = now;
      _consecutiveFailures = 0;
      _lastError = null;
      _connectionState = Esp32ConnectionState.connected;
      notifyListeners();
    } on TimeoutException {
      _recordFailure('Request timed out');
    } catch (e) {
      _recordFailure('ESP32 unreachable: $e');
    } finally {
      _inFlight = false;
    }
  }

  void _recordFailure(String reason) {
    if (_disposed) return;
    _consecutiveFailures++;
    _lastError = reason;
    _connectionState = _consecutiveFailures >= 3
        ? Esp32ConnectionState.disconnected
        : Esp32ConnectionState.reconnecting;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _isPolling = false;
    _timer?.cancel();
    _timer = null;
    if (_ownsClient) {
      _httpClient.close();
    }
    super.dispose();
  }
}
