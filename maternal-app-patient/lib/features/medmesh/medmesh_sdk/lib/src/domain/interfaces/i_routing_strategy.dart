import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';

/// Routing strategy interface.
/// All routing algorithms implement this contract, allowing them to be
/// swapped at runtime without changing the routing engine.
abstract interface class IRoutingStrategy {
  /// Determines which messages should be forwarded to [peer] from [localStore].
  ///
  /// Returns a prioritized list of messages to forward to this peer.
  /// The implementation decides based on:
  /// - Message priority
  /// - Peer's known message IDs (from inventory exchange)
  /// - Delivery predictability (for PRoPHET)
  /// - Replication count (for Spray-and-Wait)
  List<MeshMessage> selectMessagesForPeer({
    required PeerInfo peer,
    required List<MeshMessage> localStore,
    required Set<String> peerKnownIds,
  });

  /// Updates routing state after a successful encounter with [peer].
  /// Used by PRoPHET to update delivery predictability tables.
  Future<void> onEncounter(PeerInfo peer);

  /// Updates routing state after a message delivery ACK.
  Future<void> onAcknowledgement(String messageId, String deliveredTo);

  /// Returns the name of this routing algorithm for logging/analytics
  String get algorithmName;
}
