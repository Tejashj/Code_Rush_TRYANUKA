import 'dart:async';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import '../network/connection_scheduler.dart';

/// Priority engine that monitors the message queue and adjusts network
/// behavior based on the highest-priority pending message.
///
/// Ensures SOS and CRITICAL messages always trigger maximum BLE scanning,
/// while normal messages use duty-cycled scanning to preserve battery.
class PriorityEngine {
  static final _log = Logger('PriorityEngine');

  final ConnectionScheduler _scheduler;
  final MessagePriority Function() _getHighestPriority;

  Timer? _monitorTimer;
  MessagePriority _lastPriority = MessagePriority.low;
  bool _isRunning = false;

  PriorityEngine({
    required ConnectionScheduler scheduler,
    required MessagePriority Function() getHighestPriority,
  })  : _scheduler = scheduler,
        _getHighestPriority = getHighestPriority;

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    // Poll every 10 seconds
    _monitorTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkAndAdapt(),
    );
    await _checkAndAdapt();
    _log.info('PriorityEngine started');
  }

  Future<void> stop() async {
    _monitorTimer?.cancel();
    _isRunning = false;
  }

  Future<void> _checkAndAdapt() async {
    final current = _getHighestPriority();
    if (current == _lastPriority) return;

    _lastPriority = current;
    _log.info('Priority changed to: ${current.name}');

    switch (current) {
      case MessagePriority.sos:
        await _scheduler.setSosMode(true);

      case MessagePriority.critical:
        await _scheduler.setSosMode(false);
        _scheduler.adaptToPriority(MessagePriority.critical);

      case MessagePriority.high:
        await _scheduler.setSosMode(false);
        _scheduler.adaptToPriority(MessagePriority.high);

      default:
        await _scheduler.setSosMode(false);
        _scheduler.adaptToPriority(current);
    }
  }
}
