import 'dart:collection';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';

/// Priority queue for mesh messages.
///
/// Guarantees SOS messages are always processed first, followed by CRITICAL,
/// HIGH, MEDIUM, NORMAL, LOW (in descending priority order).
///
/// Within the same priority level, FIFO ordering is maintained.
/// This is a max-heap implemented via Dart's [ListQueue] per priority bucket.
class MessageQueue {
  static final _log = Logger('MessageQueue');

  // Separate queues per priority level for O(1) SOS extraction
  final Map<MessagePriority, Queue<MeshMessage>> _queues = {
    for (final p in MessagePriority.values.reversed) p: Queue<MeshMessage>(),
  };

  int _totalCount = 0;

  /// Enqueue a message with its priority
  void enqueue(MeshMessage message) {
    _queues[message.priority]!.add(message);
    _totalCount++;
    _log.fine(
      'Enqueued message ${message.id} [${message.priority.name}] '
      '(queue size: $_totalCount)',
    );
  }

  /// Dequeue the highest-priority message.
  /// Returns null if queue is empty.
  MeshMessage? dequeue() {
    // Iterate priorities from SOS down to LOW
    for (final priority in MessagePriority.values.reversed) {
      final queue = _queues[priority]!;
      if (queue.isNotEmpty) {
        _totalCount--;
        return queue.removeFirst();
      }
    }
    return null;
  }

  /// Peek at the next message without removing it
  MeshMessage? peek() {
    for (final priority in MessagePriority.values.reversed) {
      final queue = _queues[priority]!;
      if (queue.isNotEmpty) return queue.first;
    }
    return null;
  }

  /// Remove a specific message by ID (e.g., after delivery ACK)
  bool remove(String messageId) {
    for (final queue in _queues.values) {
      final found = queue.where((m) => m.id == messageId).firstOrNull;
      if (found != null) {
        queue.remove(found);
        _totalCount--;
        return true;
      }
    }
    return false;
  }

  /// Returns true if there is at least one SOS or CRITICAL message queued
  bool get hasEmergency {
    return _queues[MessagePriority.sos]!.isNotEmpty ||
        _queues[MessagePriority.critical]!.isNotEmpty;
  }

  int get length => _totalCount;
  bool get isEmpty => _totalCount == 0;
  bool get isNotEmpty => _totalCount > 0;

  /// Count of messages at a specific priority
  int countByPriority(MessagePriority priority) =>
      _queues[priority]!.length;

  void clear() {
    for (final queue in _queues.values) {
      queue.clear();
    }
    _totalCount = 0;
  }

  @override
  String toString() =>
      'MessageQueue(total: $_totalCount, sos: ${countByPriority(MessagePriority.sos)}, '
      'critical: ${countByPriority(MessagePriority.critical)}, '
      'high: ${countByPriority(MessagePriority.high)})';
}
