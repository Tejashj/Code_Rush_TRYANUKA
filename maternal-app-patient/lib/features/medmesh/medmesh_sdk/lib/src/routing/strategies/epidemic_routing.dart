import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_routing_strategy.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';

/// Epidemic routing: forward ALL messages to ALL peers.
///
/// This is the simplest DTN routing strategy. Every encountered peer
/// receives every message they don't already have.
///
/// Properties:
/// - Maximum delivery probability
/// - High bandwidth and storage overhead
/// - Best for SOS/Critical when network is sparse
///
/// Used as a component of [HybridRouting] for emergency messages.
class EpidemicRouting implements IRoutingStrategy {
  static final _log = Logger('EpidemicRouting');

  @override
  String get algorithmName => 'Epidemic';

  @override
  List<MeshMessage> selectMessagesForPeer({
    required PeerInfo peer,
    required List<MeshMessage> localStore,
    required Set<String> peerKnownIds,
  }) {
    // Send everything the peer doesn't have
    final toSend = localStore
        .where((m) =>
            m.isRoutable &&
            !peerKnownIds.contains(m.id) &&
            !m.deliveredTo.contains(peer.deviceId) &&
            m.replicationCount !=
                0) // 0 means spray-and-wait exhausted — skip
        .toList();

    // Sort by priority (SOS first, then Critical, etc.)
    toSend.sort((a, b) => b.priority.level.compareTo(a.priority.level));

    _log.fine(
      'Epidemic: ${toSend.length} messages to forward to ${peer.deviceId}',
    );
    return toSend;
  }

  @override
  Future<void> onEncounter(PeerInfo peer) async {
    // Epidemic routing needs no state
  }

  @override
  Future<void> onAcknowledgement(String messageId, String deliveredTo) async {
    // Epidemic routing needs no state
  }
}
