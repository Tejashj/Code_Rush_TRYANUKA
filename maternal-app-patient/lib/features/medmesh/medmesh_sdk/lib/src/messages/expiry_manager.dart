import 'dart:async';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_message_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';

/// Periodically purges expired messages from storage and updates state.
///
/// Runs every [interval] (default: 5 minutes).
/// - Finds all messages past their TTL
/// - Marks them as [MessageState.expired]
/// - Deletes them from the store
/// - Reports cleanup statistics
class ExpiryManager {
  static final _log = Logger('ExpiryManager');

  final IMessageStore _messageStore;
  final Duration interval;

  Timer? _timer;
  bool _isRunning = false;

  ExpiryManager({
    required IMessageStore messageStore,
    this.interval = const Duration(minutes: 5),
  }) : _messageStore = messageStore;

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    _log.info('ExpiryManager started (interval: ${interval.inMinutes}min)');
    _timer = Timer.periodic(interval, (_) => _runCleanup());
    // Run immediately on start
    await _runCleanup();
  }

  Future<void> stop() async {
    _timer?.cancel();
    _isRunning = false;
    _log.info('ExpiryManager stopped');
  }

  Future<void> _runCleanup() async {
    try {
      final deleted = await _messageStore.deleteExpired();
      if (deleted > 0) {
        _log.info('ExpiryManager: deleted $deleted expired messages');
      }
    } catch (e) {
      _log.warning('ExpiryManager cleanup error: $e');
    }
  }

  bool get isRunning => _isRunning;
}
