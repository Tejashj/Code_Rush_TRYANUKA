import 'package:equatable/equatable.dart';

/// Records a BLE encounter between this device and a peer.
/// Used by PRoPHET routing to compute delivery predictabilities.
class EncounterRecord extends Equatable {
  /// ID of the peer encountered
  final String peerDeviceId;

  /// Timestamp when the encounter started
  final DateTime encounteredAt;

  /// Duration of the BLE connection session
  final Duration sessionDuration;

  /// Number of messages exchanged during this encounter
  final int messagesExchanged;

  /// BLE RSSI at time of encounter (signal strength proxy for proximity)
  final int rssi;

  const EncounterRecord({
    required this.peerDeviceId,
    required this.encounteredAt,
    required this.sessionDuration,
    required this.messagesExchanged,
    required this.rssi,
  });

  @override
  List<Object?> get props => [peerDeviceId, encounteredAt];

  @override
  String toString() =>
      'EncounterRecord(peer: $peerDeviceId, at: $encounteredAt, '
      'duration: ${sessionDuration.inSeconds}s, msgs: $messagesExchanged)';
}
