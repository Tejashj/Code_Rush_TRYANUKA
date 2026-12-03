import 'dart:typed_data';
import 'package:isar/isar.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';

part 'message_schema.g.dart';

/// Isar collection schema for [MeshMessage].
/// Stores all DTN message data for the store-carry-forward routing loop.
@collection
class MessageSchema {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String id;

  late int protocolVersion;
  late String sourceDeviceId;
  late String destinationDeviceId;

  @Index()
  late String priorityName; // MessagePriority.name

  @Index()
  late String stateName; // MessageState.name

  late int hopCount;
  late int maxHops;

  @Index()
  late DateTime createdAt;

  @Index()
  late DateTime expiresAt;

  late DateTime updatedAt;

  late List<byte> encryptedPayload;
  late List<byte> signature;
  late List<byte> ephemeralPublicKey;
  late List<byte> nonce;
  late String payloadChecksum;
  late int sequenceNumber;
  late int replicationCount;
  late List<String> deliveredTo;
  String? locationHint;

  // --- Conversion methods ---

  MeshMessage toDomain() => MeshMessage(
        id: id,
        protocolVersion: protocolVersion,
        sourceDeviceId: sourceDeviceId,
        destinationDeviceId: destinationDeviceId,
        priority: MessagePriority.values.byName(priorityName),
        state: MessageState.values.byName(stateName),
        hopCount: hopCount,
        maxHops: maxHops,
        createdAt: createdAt,
        expiresAt: expiresAt,
        updatedAt: updatedAt,
        encryptedPayload: Uint8List.fromList(encryptedPayload),
        signature: Uint8List.fromList(signature),
        ephemeralPublicKey: Uint8List.fromList(ephemeralPublicKey),
        nonce: Uint8List.fromList(nonce),
        payloadChecksum: payloadChecksum,
        sequenceNumber: sequenceNumber,
        replicationCount: replicationCount,
        deliveredTo: List<String>.from(deliveredTo),
        locationHint: locationHint,
      );

  static MessageSchema fromDomain(MeshMessage m) {
    final schema = MessageSchema()
      ..id = m.id
      ..protocolVersion = m.protocolVersion
      ..sourceDeviceId = m.sourceDeviceId
      ..destinationDeviceId = m.destinationDeviceId
      ..priorityName = m.priority.name
      ..stateName = m.state.name
      ..hopCount = m.hopCount
      ..maxHops = m.maxHops
      ..createdAt = m.createdAt
      ..expiresAt = m.expiresAt
      ..updatedAt = m.updatedAt
      ..encryptedPayload = m.encryptedPayload.toList()
      ..signature = m.signature.toList()
      ..ephemeralPublicKey = m.ephemeralPublicKey.toList()
      ..nonce = m.nonce.toList()
      ..payloadChecksum = m.payloadChecksum
      ..sequenceNumber = m.sequenceNumber
      ..replicationCount = m.replicationCount
      ..deliveredTo = List<String>.from(m.deliveredTo)
      ..locationHint = m.locationHint;
    return schema;
  }
}
