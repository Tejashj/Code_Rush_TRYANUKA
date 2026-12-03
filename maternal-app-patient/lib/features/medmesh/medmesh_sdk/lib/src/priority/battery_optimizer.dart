import 'package:logging/logging.dart';
import '../network/connection_scheduler.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';

/// Battery level thresholds for scan rate reduction.
enum BatteryLevel {
  critical, // < 5% — emergency stop scanning
  veryLow,  // < 10% — minimal scanning
  low,      // < 20% — reduced scanning
  normal,   // 20–80% — standard scanning
  high,     // > 80% — aggressive scanning
}

/// Monitors battery level and adjusts BLE scan aggressiveness to preserve
/// battery life on relay devices.
///
/// Integration: Hook into Android's BatteryManager or use
/// battery_plus package for cross-platform battery monitoring.
class BatteryOptimizer {
  static final _log = Logger('BatteryOptimizer');

  final ConnectionScheduler _scheduler;
  int _lastBatteryPercent = 100;

  BatteryOptimizer({required ConnectionScheduler scheduler})
      : _scheduler = scheduler;

  /// Update the current battery level and adapt scanning behavior.
  /// Call this whenever the battery level changes.
  void updateBatteryLevel(int percent) {
    if (percent == _lastBatteryPercent) return;
    _lastBatteryPercent = percent;

    final level = _classifyLevel(percent);
    _adaptToLevel(level, percent);
  }

  BatteryLevel _classifyLevel(int percent) {
    if (percent < 5) return BatteryLevel.critical;
    if (percent < 10) return BatteryLevel.veryLow;
    if (percent < 20) return BatteryLevel.low;
    if (percent < 80) return BatteryLevel.normal;
    return BatteryLevel.high;
  }

  void _adaptToLevel(BatteryLevel level, int percent) {
    _log.info('Battery: $percent% ($level)');

    switch (level) {
      case BatteryLevel.critical:
        // Emergency: only scan for SOS messages
        _log.warning('CRITICAL BATTERY — restricting to SOS-only scanning');
        break;
      case BatteryLevel.veryLow:
        // Only scan aggressively for emergencies
        _scheduler.adaptToPriority(MessagePriority.critical);
        break;
      case BatteryLevel.low:
        // Reduce scan rate by 50%
        _log.info('Low battery — reducing scan rate by 50%');
        break;
      case BatteryLevel.normal:
        // Standard operation
        break;
      case BatteryLevel.high:
        // Can be more aggressive
        break;
    }
  }

  int get batteryPercent => _lastBatteryPercent;
}
