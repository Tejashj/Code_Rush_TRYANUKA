import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:chiguru_app_interface/features/monitoring/models/esp32_sensor_reading.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum Esp32ConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Polls the ESP32-S3 / Dev Module raw sensor streamer at
/// `GET http://192.168.4.1/data` (`250 ms` / `4 Hz` nominal).
///
/// Enforces:
/// - Non-overlapping in-flight HTTP requests
/// - Exponential backoff on timeouts/disconnects (`250 ms` -> `4000 ms` max)
/// - Stale-data detection when no valid packet arrives for `> 2.0 s`
/// - Zero fabricated readings when hardware is disconnected
class Esp32HttpPollingService extends ChangeNotifier {
  Esp32HttpPollingService({
    http.Client? client,
    Uri? endpoint,
    this.baseInterval = const Duration(milliseconds: 250),
    this.maxBackoff = const Duration(milliseconds: 4000),
    this.requestTimeout = const Duration(milliseconds: 800),
    this.staleThreshold = const Duration(seconds: 2),
    DateTime Function()? clock,
  })  : _ownsClient = client == null,
        _client = client ?? http.Client(),
        endpoint = endpoint ?? Uri.parse('http://192.168.4.1/data'),
        _clock = clock ?? DateTime.now;

  static const String wifiSsid = 'FSR-Monitor';
  static const String wifiPassword = '12345678';

  final Uri endpoint;
  final Duration baseInterval;
  final Duration maxBackoff;
  final Duration requestTimeout;
  final Duration staleThreshold;

  final http.Client _client;
  final bool _ownsClient;
  final DateTime Function() _clock;

  Timer? _nextPollTimer;
  Timer? _staleWatchTimer;
  bool _isPolling = false;
  bool _inFlight = false;
  bool _disposed = false;
  int _consecutiveFailures = 0;

  Esp32ConnectionState _connectionState = Esp32ConnectionState.disconnected;
  Esp32SensorReading? _latestReading;
  DateTime? _lastValidPacketAt;
  DateTime? _pollingStartedAt;
  String? _lastError;
  int _packetCount = 0;

  bool get isPolling => _isPolling;
  bool get isInFlight => _inFlight;
  int get consecutiveFailures => _consecutiveFailures;
  int get packetCount => _packetCount;
  Esp32ConnectionState get connectionState => _connectionState;
  Esp32SensorReading? get latestReading => _latestReading;
  DateTime? get lastValidPacketAt => _lastValidPacketAt;
  String? get lastError => _lastError;

  /// True when polling is active and no valid packet has arrived within [staleThreshold].
  bool get isStale {
    if (!_isPolling) return false;
    final ref = _lastValidPacketAt ?? _pollingStartedAt;
    if (ref == null) return false;
    return _clock().difference(ref) > staleThreshold;
  }

  /// Current delay before the next scheduled poll.
  Duration get currentPollDelay {
    if (_consecutiveFailures <= 0) return baseInterval;
    final factor = math.pow(2, _consecutiveFailures.clamp(0, 6)).toInt();
    final ms = (baseInterval.inMilliseconds * factor)
        .clamp(baseInterval.inMilliseconds, maxBackoff.inMilliseconds);
    return Duration(milliseconds: ms);
  }

  void startPolling() {
    if (_disposed || _isPolling) return;
    _isPolling = true;
    _consecutiveFailures = 0;
    _lastError = null;
    _pollingStartedAt = _clock();
    _connectionState = Esp32ConnectionState.connecting;
    notifyListeners();

    _staleWatchTimer?.cancel();
    _staleWatchTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) {
        if (!_disposed && _isPolling) {
          notifyListeners();
        }
      },
    );

    unawaited(_pollOnce());
  }

  void stopPolling() {
    _nextPollTimer?.cancel();
    _nextPollTimer = null;
    _staleWatchTimer?.cancel();
    _staleWatchTimer = null;
    if (!_isPolling && _connectionState == Esp32ConnectionState.disconnected) {
      return;
    }
    _isPolling = false;
    _consecutiveFailures = 0;
    _connectionState = Esp32ConnectionState.disconnected;
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Executes a single non-overlapping poll cycle (exposed for deterministic tests).
  Future<void> pollNow() => _pollOnce();

  Future<void> _pollOnce() async {
    if (_disposed || !_isPolling || _inFlight) return;
    _inFlight = true;

    try {
      final response = await _client.get(endpoint).timeout(requestTimeout);
      if (_disposed || !_isPolling) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final now = _clock();
          _latestReading =
              Esp32SensorReading.fromJson(decoded, receivedAt: now);
          _lastValidPacketAt = now;
          _consecutiveFailures = 0;
          _lastError = null;
          _packetCount++;
          _connectionState = Esp32ConnectionState.connected;
        } else {
          _recordFailure('Unexpected JSON payload from ESP32.');
        }
      } else {
        _recordFailure('HTTP ${response.statusCode} from ESP32.');
      }
    } catch (e) {
      if (!_disposed && _isPolling) {
        _recordFailure(e.toString());
      }
    } finally {
      _inFlight = false;
      if (!_disposed && _isPolling) {
        notifyListeners();
        _scheduleNextPoll();
      }
    }
  }

  void _recordFailure(String message) {
    _consecutiveFailures++;
    _lastError = message;
    _connectionState = _lastValidPacketAt != null
        ? Esp32ConnectionState.reconnecting
        : Esp32ConnectionState.connecting;
  }

  void _scheduleNextPoll() {
    _nextPollTimer?.cancel();
    if (_disposed || !_isPolling) return;
    _nextPollTimer = Timer(currentPollDelay, () {
      unawaited(_pollOnce());
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _nextPollTimer?.cancel();
    _nextPollTimer = null;
    _staleWatchTimer?.cancel();
    _staleWatchTimer = null;
    _isPolling = false;
    if (_ownsClient) {
      _client.close();
    }
    super.dispose();
  }
}
