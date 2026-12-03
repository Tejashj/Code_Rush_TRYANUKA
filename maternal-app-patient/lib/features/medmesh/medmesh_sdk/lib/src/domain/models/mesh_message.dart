import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../enums/message_state.dart';
import '../enums/message_priority.dart';

/// Core message entity in the MedMesh DTN network.
///
/// A [MeshMessage] carries an encrypted, opaque payload through the mesh.
/// Relay devices can only see the metadata fields; the [encryptedPayload]
/// is always encrypted with the destination's public key and is completely
/// opaque to any intermediate relay.
///
/// Privacy guarantee: No medical information is ever visible to relay nodes.
class MeshMessage extends Equatable {
  /// Globally unique message identifier (UUID v4)
  final String id;

  /// Version of the MedMesh protocol this message was created with
  final int protocolVersion;

  /// Identifier of the source device (NOT the patient's name — device ID only)
  final String sourceDeviceId;

  /// Identifier of the destination device (doctor's device ID)
  final String destinationDeviceId;

  /// Message priority level — determines routing aggressiveness
  final MessagePriority priority;

  /// Current lifecycle state
  final MessageState state;

  /// Number of relay hops this message has traversed
  final int hopCount;

  /// Maximum allowed hops (TTL in hops)
  final int maxHops;

  /// UTC timestamp when this message was originally created
  final DateTime createdAt;

  /// UTC timestamp after which this message must be deleted
  final DateTime expiresAt;

  /// UTC timestamp of last state update
  final DateTime updatedAt;

  /// Encrypted and signed payload — opaque binary blob to relay devices
  /// Contains: AES-GCM encrypted (patient vitals, risk level, timestamp)
  final Uint8List encryptedPayload;

  /// Ed25519 signature over the plaintext message metadata + payload hash
  final Uint8List signature;

  /// Ephemeral X25519 public key used for this message's ECDH key exchange
  final Uint8List ephemeralPublicKey;

  /// AES-GCM nonce (96-bit / 12 bytes) — must be unique per message
  final Uint8List nonce;

  /// SHA-256 checksum of the encrypted payload for integrity verification
  final String payloadChecksum;

  /// Sequence number of this specific hop (for replay prevention)
  final int sequenceNumber;

  /// Number of times this message has been replicated (for Spray-and-Wait)
  final int replicationCount;

  /// Known device IDs that have already received this message
  /// (used by routing engine to avoid re-sending)
  final List<String> deliveredTo;

  /// Optional: anonymized location hint (grid cell, not GPS) for routing hints
  final String? locationHint;

  const MeshMessage({
    required this.id,
    required this.protocolVersion,
    required this.sourceDeviceId,
    required this.destinationDeviceId,
    required this.priority,
    required this.state,
    required this.hopCount,
    required this.maxHops,
    required this.createdAt,
    required this.expiresAt,
    required this.updatedAt,
    required this.encryptedPayload,
    required this.signature,
    required this.ephemeralPublicKey,
    required this.nonce,
    required this.payloadChecksum,
    required this.sequenceNumber,
    required this.replicationCount,
    this.deliveredTo = const [],
    this.locationHint,
  });

  /// Returns true if this message has exceeded its TTL
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Returns true if this message has exceeded its maximum hop count
  bool get isHopLimitReached => hopCount >= maxHops;

  /// Returns true if this message can still be routed
  bool get isRoutable => !isExpired && !isHopLimitReached;

  /// Duration remaining until expiry
  Duration get timeToExpiry => expiresAt.difference(DateTime.now());

  /// Returns a copy with incremented hop count and updated timestamp
  MeshMessage withIncrementedHop() => copyWith(
        hopCount: hopCount + 1,
        updatedAt: DateTime.now().toUtc(),
      );

  /// Returns a copy with updated state
  MeshMessage withState(MessageState newState) => copyWith(
        state: newState,
        updatedAt: DateTime.now().toUtc(),
      );

  /// Returns a copy with a new peer added to deliveredTo
  MeshMessage withDeliveredTo(String deviceId) => copyWith(
        deliveredTo: [...deliveredTo, deviceId],
        updatedAt: DateTime.now().toUtc(),
      );

  MeshMessage copyWith({
    String? id,
    int? protocolVersion,
    String? sourceDeviceId,
    String? destinationDeviceId,
    MessagePriority? priority,
    MessageState? state,
    int? hopCount,
    int? maxHops,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? updatedAt,
    Uint8List? encryptedPayload,
    Uint8List? signature,
    Uint8List? ephemeralPublicKey,
    Uint8List? nonce,
    String? payloadChecksum,
    int? sequenceNumber,
    int? replicationCount,
    List<String>? deliveredTo,
    String? locationHint,
  }) {
    return MeshMessage(
      id: id ?? this.id,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      destinationDeviceId: destinationDeviceId ?? this.destinationDeviceId,
      priority: priority ?? this.priority,
      state: state ?? this.state,
      hopCount: hopCount ?? this.hopCount,
      maxHops: maxHops ?? this.maxHops,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      updatedAt: updatedAt ?? this.updatedAt,
      encryptedPayload: encryptedPayload ?? this.encryptedPayload,
      signature: signature ?? this.signature,
      ephemeralPublicKey: ephemeralPublicKey ?? this.ephemeralPublicKey,
      nonce: nonce ?? this.nonce,
      payloadChecksum: payloadChecksum ?? this.payloadChecksum,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      replicationCount: replicationCount ?? this.replicationCount,
      deliveredTo: deliveredTo ?? this.deliveredTo,
      locationHint: locationHint ?? this.locationHint,
    );
  }

  @override
  List<Object?> get props => [
        id,
        protocolVersion,
        sourceDeviceId,
        destinationDeviceId,
        priority,
        state,
        hopCount,
        maxHops,
        createdAt,
        expiresAt,
        sequenceNumber,
      ];

  @override
  String toString() =>
      'MeshMessage(id: $id, priority: $priority, state: $state, '
      'hops: $hopCount/$maxHops, expires: $expiresAt)';
}
