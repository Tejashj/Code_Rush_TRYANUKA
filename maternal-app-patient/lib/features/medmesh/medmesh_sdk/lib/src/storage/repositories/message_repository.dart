import 'dart:async';
import 'package:isar/isar.dart';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_message_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import '../isar_database.dart';
import '../schemas/message_schema.dart';

/// Isar-backed implementation of [IMessageStore].
/// All reads/writes are asynchronous and use Isar's reactive queries.
class MessageRepository implements IMessageStore {
  static final _log = Logger('MessageRepository');

  Isar get _db => IsarDatabase.instance;

  final _incomingController = StreamController<MeshMessage>.broadcast();

  @override
  Stream<MeshMessage> get incomingMessages => _incomingController.stream;

  @override
  Future<void> save(MeshMessage message) async {
    final schema = MessageSchema.fromDomain(message);
    await _db.writeTxn(() async {
      await _db.messageSchemas.put(schema);
    });
    // Notify listeners if this is a newly received message
    if (message.state == MessageState.received) {
      _incomingController.add(message);
    }
    _log.fine('Saved message: ${message.id} [${message.state.name}]');
  }

  @override
  Future<MeshMessage?> findById(String id) async {
    final schema = await _db.messageSchemas
        .filter()
        .idEqualTo(id)
        .findFirst();
    return schema?.toDomain();
  }

  @override
  Future<List<MeshMessage>> findByState(MessageState state) async {
    final schemas = await _db.messageSchemas
        .filter()
        .stateNameEqualTo(state.name)
        .findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<List<MeshMessage>> findRoutable() async {
    final now = DateTime.now().toUtc();
    final schemas = await _db.messageSchemas
        .filter()
        .expiresAtGreaterThan(now)
        .and()
        .not()
        .stateNameEqualTo(MessageState.delivered.name)
        .and()
        .not()
        .stateNameEqualTo(MessageState.deleted.name)
        .and()
        .not()
        .stateNameEqualTo(MessageState.expired.name)
        .findAll();

    // Further filter: hop count must not exceed maxHops
    return schemas
        .map((s) => s.toDomain())
        .where((m) => !m.isHopLimitReached)
        .toList();
  }

  @override
  Future<List<MeshMessage>> findByPriority(MessagePriority priority) async {
    final schemas = await _db.messageSchemas
        .filter()
        .priorityNameEqualTo(priority.name)
        .findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<List<MeshMessage>> findForDestination(
      String destinationDeviceId) async {
    final schemas = await _db.messageSchemas
        .filter()
        .destinationDeviceIdEqualTo(destinationDeviceId)
        .findAll();
    return schemas.map((s) => s.toDomain()).toList();
  }

  @override
  Future<void> delete(String id) async {
    await _db.writeTxn(() async {
      await _db.messageSchemas
          .filter()
          .idEqualTo(id)
          .deleteAll();
    });
    _log.fine('Deleted message: $id');
  }

  @override
  Future<int> deleteExpired() async {
    final now = DateTime.now().toUtc();
    int count = 0;
    await _db.writeTxn(() async {
      count = await _db.messageSchemas
          .filter()
          .expiresAtLessThan(now)
          .deleteAll();
    });
    if (count > 0) {
      _log.info('Deleted $count expired messages');
    }
    return count;
  }

  @override
  Future<int> count() => _db.messageSchemas.count();

  @override
  Future<Set<String>> getAllIds() async {
    final schemas = await _db.messageSchemas.where().findAll();
    return schemas.map((s) => s.id).toSet();
  }

  /// Dispose the incoming message stream
  Future<void> dispose() async {
    await _incomingController.close();
  }
}
