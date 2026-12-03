import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import '../enums/message_priority.dart';
import '../enums/message_state.dart';

/// Message storage repository interface.
/// Abstracts the Isar database from the business logic.
abstract interface class IMessageStore {
  /// Save or update a message
  Future<void> save(MeshMessage message);

  /// Retrieve a message by ID, returns null if not found
  Future<MeshMessage?> findById(String id);

  /// Retrieve all messages in a given state
  Future<List<MeshMessage>> findByState(MessageState state);

  /// Retrieve all messages that can still be routed (not expired, not at hop limit)
  Future<List<MeshMessage>> findRoutable();

  /// Retrieve all messages with a given priority
  Future<List<MeshMessage>> findByPriority(MessagePriority priority);

  /// Retrieve all messages destined for a specific device
  Future<List<MeshMessage>> findForDestination(String destinationDeviceId);

  /// Delete a message by ID
  Future<void> delete(String id);

  /// Delete all messages that have expired
  Future<int> deleteExpired();

  /// Returns the count of currently stored messages
  Future<int> count();

  /// Returns all message IDs currently in storage (for inventory exchange)
  Future<Set<String>> getAllIds();

  /// Stream of newly arrived messages (for reactive updates)
  Stream<MeshMessage> get incomingMessages;
}
