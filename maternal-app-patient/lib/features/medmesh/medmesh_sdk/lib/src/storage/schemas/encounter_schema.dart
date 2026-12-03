import 'package:isar/isar.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/encounter_record.dart';

part 'encounter_schema.g.dart';

/// Isar collection for [EncounterRecord] — DTN encounter history for PRoPHET.
@collection
class EncounterSchema {
  Id isarId = Isar.autoIncrement;

  @Index()
  late String peerDeviceId;

  @Index()
  late DateTime encounteredAt;

  late int sessionDurationSeconds;
  late int messagesExchanged;
  late int rssi;

  EncounterRecord toDomain() => EncounterRecord(
        peerDeviceId: peerDeviceId,
        encounteredAt: encounteredAt,
        sessionDuration: Duration(seconds: sessionDurationSeconds),
        messagesExchanged: messagesExchanged,
        rssi: rssi,
      );

  static EncounterSchema fromDomain(EncounterRecord r) {
    return EncounterSchema()
      ..peerDeviceId = r.peerDeviceId
      ..encounteredAt = r.encounteredAt
      ..sessionDurationSeconds = r.sessionDuration.inSeconds
      ..messagesExchanged = r.messagesExchanged
      ..rssi = r.rssi;
  }
}
