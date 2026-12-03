import 'dart:async';
import 'package:logging/logging.dart';
import '../ble/ble_scanner.dart';
import '../ble/constants/ble_constants.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';

/// Adaptive BLE connection scheduler.
///
/// Implements duty cycling: scan for [scanWindow], rest for [restInterval],
/// repeat. Intervals are dynamically adjusted based on:
/// - Current message priority (SOS → maximum scan rate)
/// - Battery level (low battery → reduce scan rate)
/// - Time of day / idle mode
///
/// This is the primary battery optimization mechanism.
class ConnectionScheduler {
  static final _log = Logger('ConnectionScheduler');

  final BleScanner _scanner;
  final String _localDeviceId;

  Timer? _scanTimer;
  Timer? _restTimer;
  bool _isRunning = false;
  bool _sosMode = false;
  bool _isScanning = false;

  /// Current effective scan window
  Duration _scanWindow = BleConstants.baseScanWindow;

  /// Current effective rest interval
  Duration _restInterval = BleConstants.baseScanInterval;

  /// Exponential backoff multiplier (increased on connection failures)
  double _backoffMultiplier = 1.0;

  ConnectionScheduler({
    required BleScanner scanner,
    required String localDeviceId,
  })  : _scanner = scanner,
        _localDeviceId = localDeviceId;

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    _log.info('ConnectionScheduler started');
    await _startScanCycle();
  }

  Future<void> stop() async {
    if (!_isRunning) return;
    _isRunning = false;
    _scanTimer?.cancel();
    _restTimer?.cancel();
    await _scanner.stopScanning();
    _log.info('ConnectionScheduler stopped');
  }

  /// Enable SOS mode — maximum scan frequency for emergency delivery
  Future<void> setSosMode(bool enabled) async {
    _sosMode = enabled;
    if (enabled) {
      _scanWindow = BleConstants.sosScanWindow;
      _restInterval = BleConstants.sosScanInterval;
      _backoffMultiplier = 1.0;
      _log.warning('ConnectionScheduler: SOS mode ON');
    } else {
      _scanWindow = BleConstants.baseScanWindow;
      _restInterval = BleConstants.baseScanInterval;
      _log.info('ConnectionScheduler: SOS mode OFF');
    }
    // Restart the cycle with new intervals
    if (_isRunning) {
      _scanTimer?.cancel();
      _restTimer?.cancel();
      await _startScanCycle();
    }
  }

  /// Adjust scan aggressiveness based on highest pending message priority
  void adaptToPriority(MessagePriority highestPriority) {
    if (_sosMode) return; // SOS overrides everything

    final multiplier = highestPriority.scanIntervalMultiplier;
    _scanWindow = Duration(
      milliseconds:
          (BleConstants.baseScanWindow.inMilliseconds * multiplier).round(),
    );
    _restInterval = Duration(
      milliseconds: (BleConstants.baseScanInterval.inMilliseconds *
              multiplier *
              _backoffMultiplier)
          .round(),
    );
    _log.fine(
      'Scan adapted to ${highestPriority.name}: '
      'window=${_scanWindow.inSeconds}s, rest=${_restInterval.inSeconds}s',
    );
  }

  /// Apply exponential backoff after a connection failure
  void applyBackoff() {
    _backoffMultiplier = (_backoffMultiplier * 1.5).clamp(1.0, 8.0);
    _log.fine('Backoff applied: multiplier=$_backoffMultiplier');
  }

  /// Reset backoff after a successful connection
  void resetBackoff() {
    _backoffMultiplier = 1.0;
  }

  Future<void> _startScanCycle() async {
    if (!_isRunning) return;

    // Scan phase
    _isScanning = true;
    _log.fine('Scan phase starting (window: ${_scanWindow.inSeconds}s)');
    await _scanner.startScanning(localDeviceId: _localDeviceId);

    // Schedule end of scan window
    _scanTimer = Timer(_scanWindow, () async {
      if (!_isRunning) return;
      await _scanner.stopScanning();
      _isScanning = false;

      // Rest phase
      _log.fine('Rest phase (${_restInterval.inSeconds}s)');
      _restTimer = Timer(_restInterval, () {
        if (_isRunning) _startScanCycle();
      });
    });
  }

  bool get isScanning => _isScanning;
  bool get isSosMode => _sosMode;
}
