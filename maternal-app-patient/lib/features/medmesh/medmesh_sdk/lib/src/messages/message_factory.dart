import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/ble/constants/ble_constants.dart';

/// Factory for creating properly initialized [MeshMessage] instances.
///
/// Ensures all required fields (UUID, timestamps, TTL, nonce, version)
/// are correctly set for new outgoing messages.
class MessageFactory {
  static final _log = Logger('MessageFactory');
  static const _uuid = Uuid();

  /// Create a new mesh message for an alert payload.
  /// The payload must be separately encrypted via [MessageEncryptor].
  static MeshMessage createAlertMessage({
    required String sourceDeviceId,
    required String destinationDeviceId,
    required MessagePriority priority,
    Uint8List? encryptedPayload,
    String? locationHint,
  }) {
    final now = DateTime.now().toUtc();
    final ttl = Duration(hours: priority.ttlHours);
    final maxHops = priority.maxHops;
    final replicationCount = priority.maxReplications == -1
        ? 999999 // Unlimited for SOS
        : priority.maxReplications;

    final message = MeshMessage(
      id: _uuid.v4(),
      protocolVersion: BleConstants.protocolVersion,
      sourceDeviceId: sourceDeviceId,
      destinationDeviceId: destinationDeviceId,
      priority: priority,
      state: MessageState.created,
      hopCount: 0,
      maxHops: maxHops,
      createdAt: now,
      expiresAt: now.add(ttl),
      updatedAt: now,
      encryptedPayload: encryptedPayload ?? Uint8List(0),
      signature: Uint8List(64), // Will be set by MessageEncryptor
      ephemeralPublicKey: Uint8List(32), // Will be set by MessageEncryptor
      nonce: Uint8List(12), // Will be set by MessageEncryptor
      payloadChecksum: '',
      sequenceNumber: _generateSequenceNumber(),
      replicationCount: replicationCount,
      locationHint: locationHint,
    );

    _log.info(
      'Created message ${message.id} [${priority.name}] '
      'TTL: ${ttl.inHours}h, maxHops: $maxHops',
    );
    return message;
  }

  /// Create an acknowledgement for a received message
  static MeshMessage createAck({
    required String originalMessageId,
    required String sourceDeviceId,
    required String destinationDeviceId,
  }) {
    final now = DateTime.now().toUtc();
    return MeshMessage(
      id: 'ack_${originalMessageId.substring(0, 8)}',
      protocolVersion: BleConstants.protocolVersion,
      sourceDeviceId: sourceDeviceId,
      destinationDeviceId: destinationDeviceId,
      priority: MessagePriority.high,
      state: MessageState.created,
      hopCount: 0,
      maxHops: 20,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
      updatedAt: now,
      encryptedPayload: Uint8List(0),
      signature: Uint8List(64),
      ephemeralPublicKey: Uint8List(32),
      nonce: Uint8List(12),
      payloadChecksum: '',
      sequenceNumber: _generateSequenceNumber(),
      replicationCount: 10,
    );
  }

  static int _sequenceCounter = 0;
  static int _generateSequenceNumber() => ++_sequenceCounter;
}
