import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_routing_strategy.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';

/// Spray-and-Wait routing.
///
/// Phase 1 (Spray): Forward L copies of a message to L distinct peers.
/// Phase 2 (Wait): Once L copies are in the network, each copy waits
///                 until it directly encounters the destination.
///
/// This significantly reduces network overhead vs. Epidemic while
/// maintaining reasonable delivery probability.
///
/// The [replicationCount] field in [MeshMessage] tracks remaining copies.
/// When [replicationCount] == 1, the message is in "wait" mode.
class SprayAndWaitRouting implements IRoutingStrategy {
  static final _log = Logger('SprayAndWaitRouting');

  /// Default number of copies to spray (L parameter)
  final int defaultCopies;

  SprayAndWaitRouting({this.defaultCopies = 6});

  @override
  String get algorithmName => 'SprayAndWait';

  @override
  List<MeshMessage> selectMessagesForPeer({
    required PeerInfo peer,
    required List<MeshMessage> localStore,
    required Set<String> peerKnownIds,
  }) {
    final toSend = <MeshMessage>[];

    for (final message in localStore) {
      if (!message.isRoutable) continue;
      if (peerKnownIds.contains(message.id)) continue;
      if (message.deliveredTo.contains(peer.deviceId)) continue;

      // Direct delivery: always send if destination matches
      if (message.destinationDeviceId == peer.deviceId) {
        toSend.add(message);
        continue;
      }

      // Spray phase: have more than 1 copy remaining
      if (message.replicationCount > 1) {
        toSend.add(message);
      }
      // Wait phase (replicationCount == 1): only forward to destination
    }

    toSend.sort((a, b) => b.priority.level.compareTo(a.priority.level));
    _log.fine(
      'SprayAndWait: ${toSend.length} messages to forward to ${peer.deviceId}',
    );
    return toSend;
  }

  /// When forwarding, halve the remaining copies (binary spray)
  MeshMessage sprayHalf(MeshMessage message) {
    final half = (message.replicationCount / 2).ceil();
    return message.copyWith(replicationCount: half);
  }

  @override
  Future<void> onEncounter(PeerInfo peer) async {}

  @override
  Future<void> onAcknowledgement(String messageId, String deliveredTo) async {}
}
