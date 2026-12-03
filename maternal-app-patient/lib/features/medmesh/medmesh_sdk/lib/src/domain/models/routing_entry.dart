import 'package:equatable/equatable.dart';

/// PRoPHET routing table entry for a specific destination device.
///
/// Tracks delivery predictability P(a,b) — the probability that this
/// device will deliver a message to [destinationDeviceId] based on
/// historical encounter frequency.
class RoutingEntry extends Equatable {
  /// Destination device ID
  final String destinationDeviceId;

  /// Delivery predictability P ∈ [0.0, 1.0]
  /// Updated each time we encounter [destinationDeviceId] directly
  final double deliveryPredictability;

  /// Timestamp of last predictability update
  final DateTime lastUpdated;

  /// Total direct encounters with this destination
  final int encounterCount;

  const RoutingEntry({
    required this.destinationDeviceId,
    required this.deliveryPredictability,
    required this.lastUpdated,
    required this.encounterCount,
  });

  RoutingEntry copyWith({
    double? deliveryPredictability,
    DateTime? lastUpdated,
    int? encounterCount,
  }) {
    return RoutingEntry(
      destinationDeviceId: destinationDeviceId,
      deliveryPredictability:
          deliveryPredictability ?? this.deliveryPredictability,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      encounterCount: encounterCount ?? this.encounterCount,
    );
  }

  @override
  List<Object?> get props => [destinationDeviceId];

  @override
  String toString() =>
      'RoutingEntry(dest: $destinationDeviceId, P: '
      '${deliveryPredictability.toStringAsFixed(3)}, '
      'encounters: $encounterCount)';
}
