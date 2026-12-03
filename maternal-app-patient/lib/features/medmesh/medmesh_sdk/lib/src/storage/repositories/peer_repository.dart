import 'package:isar/isar.dart';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_peer_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/encounter_record.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/routing_entry.dart';
import '../isar_database.dart';
import '../schemas/peer_schema.dart';
import '../schemas/encounter_schema.dart';
import '../schemas/routing_schema.dart';

/// Isar-backed implementation of [IPeerStore].
class PeerRepository implements IPeerStore {
  static final _log = Logger('PeerRepository');

  Isar get _db => IsarDatabase.instance;

  @override
  Future<void> savePeer(PeerInfo peer) async {
    final schema = PeerSchema.fromDomain(peer);
    await _db.writeTxn(() async {
      // Find existing by deviceId and update, or insert new
      final existing = await _db.peerSchemas
          .filter()
          .deviceIdEqualTo(peer.deviceId)
          .findFirst();
      if (existing != null) {
        schema.isarId = existing.isarId;
      }
      await _db.peerSchemas.put(schema);
    });
    _log.fine('Saved peer: ${peer.deviceId}');
  }

  @override
  Future<PeerInfo?> findPeerById(String deviceId) async {
    final schema = await _db.peerSchemas
        .filter()
        .deviceIdEqualTo(deviceId)
        .findFirst();
    return schema?.toDomain();
  }

  @override
  Future<List<PeerInfo>> getAllPeers() async {
    final schemas = await _db.peerSchemas.where().findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<void> recordEncounter(EncounterRecord encounter) async {
    final schema = EncounterSchema.fromDomain(encounter);
    await _db.writeTxn(() async {
      await _db.encounterSchemas.put(schema);
    });
    _log.fine(
      'Recorded encounter with ${encounter.peerDeviceId} '
      '(${encounter.messagesExchanged} messages)',
    );
  }

  @override
  Future<List<EncounterRecord>> getEncounters(String peerDeviceId) async {
    final schemas = await _db.encounterSchemas
        .filter()
        .peerDeviceIdEqualTo(peerDeviceId)
        .sortByEncounteredAtDesc()
        .findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<void> saveRoutingEntry(RoutingEntry entry) async {
    final schema = RoutingSchema.fromDomain(entry);
    await _db.writeTxn(() async {
      final existing = await _db.routingSchemas
          .filter()
          .destinationDeviceIdEqualTo(entry.destinationDeviceId)
          .findFirst();
      if (existing != null) {
        schema.isarId = existing.isarId;
      }
      await _db.routingSchemas.put(schema);
    });
  }

  @override
  Future<RoutingEntry?> getRoutingEntry(String destinationDeviceId) async {
    final schema = await _db.routingSchemas
        .filter()
        .destinationDeviceIdEqualTo(destinationDeviceId)
        .findFirst();
    return schema?.toDomain();
  }

  @override
  Future<List<RoutingEntry>> getAllRoutingEntries() async {
    final schemas = await _db.routingSchemas.where().findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<int> pruneOldPeers(Duration maxAge) async {
    final cutoff = DateTime.now().toUtc().subtract(maxAge);
    int count = 0;
    await _db.writeTxn(() async {
      count = await _db.peerSchemas
          .filter()
          .lastSeenLessThan(cutoff)
          .deleteAll();
    });
    if (count > 0) {
      _log.info('Pruned $count stale peer records');
    }
    return count;
  }
}
