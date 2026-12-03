import 'package:equatable/equatable.dart';

/// Records a successful message delivery acknowledgement.
class DeliveryReceipt extends Equatable {
  /// ID of the message that was delivered
  final String messageId;

  /// Device ID that acknowledged delivery
  final String acknowledgedBy;

  /// Timestamp when ACK was received
  final DateTime acknowledgedAt;

  /// Number of hops the message traversed before delivery
  final int totalHops;

  /// Total time from message creation to delivery
  final Duration deliveryLatency;

  const DeliveryReceipt({
    required this.messageId,
    required this.acknowledgedBy,
    required this.acknowledgedAt,
    required this.totalHops,
    required this.deliveryLatency,
  });

  @override
  List<Object?> get props => [messageId, acknowledgedBy];

  @override
  String toString() =>
      'DeliveryReceipt(msgId: $messageId, hops: $totalHops, '
      'latency: ${deliveryLatency.inSeconds}s)';
}
