import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../enums/peer_role.dart';

/// Describes a discovered peer device in the MedMesh network.
///
/// Privacy design: Contains NO patient data. Relay devices exchange only
/// this metadata during the BLE advertisement phase.
class PeerInfo extends Equatable {
  /// Unique device identifier (UUID v4, generated once on app install)
  final String deviceId;

  /// Role of this device in the network
  final PeerRole role;

  /// Ed25519 public key of this device (for message encryption + verification)
  final Uint8List publicKey;

  /// MedMesh protocol version supported by this device
  final int protocolVersion;

  /// BLE RSSI at time of discovery (signal strength, used for routing hints)
  final int? rssi;

  /// Timestamp of last successful encounter with this peer
  final DateTime lastSeen;

  /// Number of successful message exchanges with this peer (for PRoPHET)
  final int encounterCount;

  /// Set of message IDs this peer has already seen (exchanged during handshake)
  final Set<String> knownMessageIds;

  /// Battery level percentage reported by this peer (0-100, null if unknown)
  final int? batteryLevel;

  /// Optional: anonymized grid-cell location for routing hints
  final String? locationHint;

  const PeerInfo({
    required this.deviceId,
    required this.role,
    required this.publicKey,
    required this.protocolVersion,
    required this.lastSeen,
    required this.encounterCount,
    this.rssi,
    this.knownMessageIds = const {},
    this.batteryLevel,
    this.locationHint,
  });

  PeerInfo copyWith({
    String? deviceId,
    PeerRole? role,
    Uint8List? publicKey,
    int? protocolVersion,
    int? rssi,
    DateTime? lastSeen,
    int? encounterCount,
    Set<String>? knownMessageIds,
    int? batteryLevel,
    String? locationHint,
  }) {
    return PeerInfo(
      deviceId: deviceId ?? this.deviceId,
      role: role ?? this.role,
      publicKey: publicKey ?? this.publicKey,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      rssi: rssi ?? this.rssi,
      lastSeen: lastSeen ?? this.lastSeen,
      encounterCount: encounterCount ?? this.encounterCount,
      knownMessageIds: knownMessageIds ?? this.knownMessageIds,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      locationHint: locationHint ?? this.locationHint,
    );
  }

  @override
  List<Object?> get props => [deviceId, role, protocolVersion];

  @override
  String toString() =>
      'PeerInfo(deviceId: $deviceId, role: $role, rssi: $rssi, '
      'encounters: $encounterCount, lastSeen: $lastSeen)';
}
