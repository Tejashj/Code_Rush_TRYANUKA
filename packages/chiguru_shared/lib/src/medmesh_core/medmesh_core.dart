/// Pure-Dart MedMesh protocol constants & wire types shared across apps.
abstract final class MedMeshProtocolConstants {
  static const String meshServiceUuid = '6ba00001-0001-11ee-be56-0242ac120002';
  static const String deviceAdvertCharUuid = '6ba00002-0001-11ee-be56-0242ac120002';
  static const String capabilityCharUuid = '6ba00003-0001-11ee-be56-0242ac120002';
  static const String inventoryCharUuid = '6ba00004-0001-11ee-be56-0242ac120002';
  static const String transferCharUuid = '6ba00005-0001-11ee-be56-0242ac120002';
  static const String ackCharUuid = '6ba00006-0001-11ee-be56-0242ac120002';
  static const int protocolVersion = 1;
  static const int targetMtu = 512;
  static const int minRssiThreshold = -85;
}

enum MedMeshPriority {
  low,
  normal,
  medium,
  high,
  critical,
  sos,
}

enum MedMeshPeerRole {
  patient,
  ashaWorker,
  relay,
  doctor,
}
