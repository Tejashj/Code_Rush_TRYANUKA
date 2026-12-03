import 'dart:typed_data';
import 'package:isar/isar.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/peer_role.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';

part 'peer_schema.g.dart';

/// Isar collection schema for [PeerInfo].
@collection
class PeerSchema {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String deviceId;

  late String roleName;
  late List<byte> publicKey;
  late int protocolVersion;

  @Index()
  late DateTime lastSeen;

  late int encounterCount;
  late List<String> knownMessageIds;
  int? batteryLevel;
  int? rssi;
  String? locationHint;

  PeerInfo toDomain() => PeerInfo(
        deviceId: deviceId,
        role: PeerRole.values.byName(roleName),
        publicKey: Uint8List.fromList(publicKey),
        protocolVersion: protocolVersion,
        lastSeen: lastSeen,
        encounterCount: encounterCount,
        knownMessageIds: Set<String>.from(knownMessageIds),
        batteryLevel: batteryLevel,
        rssi: rssi,
        locationHint: locationHint,
      );

  static PeerSchema fromDomain(PeerInfo p) {
    return PeerSchema()
      ..deviceId = p.deviceId
      ..roleName = p.role.name
      ..publicKey = p.publicKey.toList()
      ..protocolVersion = p.protocolVersion
      ..lastSeen = p.lastSeen
      ..encounterCount = p.encounterCount
      ..knownMessageIds = p.knownMessageIds.toList()
      ..batteryLevel = p.batteryLevel
      ..rssi = p.rssi
      ..locationHint = p.locationHint;
  }
}
