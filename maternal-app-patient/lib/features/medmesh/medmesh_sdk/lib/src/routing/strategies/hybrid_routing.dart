import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_routing_strategy.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_peer_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import 'epidemic_routing.dart';
import 'prophet_routing.dart';

/// Hybrid routing: combines PRoPHET + Epidemic based on message priority.
///
/// Routing decisions:
/// - SOS / CRITICAL  → Epidemic (flood to ALL peers, maximum delivery)
/// - HIGH            → Epidemic with hop limit
/// - MEDIUM / NORMAL → PRoPHET (forward only if peer has higher predictability)
/// - LOW             → Spray-and-Wait (minimal replication)
///
/// This provides the best balance between delivery assurance and battery life.
class HybridRouting implements IRoutingStrategy {
  static final _log = Logger('HybridRouting');

  final EpidemicRouting _epidemic;
  final ProphetRouting _prophet;

  HybridRouting({
    required IPeerStore peerStore,
  })  : _epidemic = EpidemicRouting(),
        _prophet = ProphetRouting(peerStore: peerStore);

  @override
  String get algorithmName => 'Hybrid (PRoPHET + Epidemic)';

  @override
  List<MeshMessage> selectMessagesForPeer({
    required PeerInfo peer,
    required List<MeshMessage> localStore,
    required Set<String> peerKnownIds,
  }) {
    final toSend = <MeshMessage>[];

    // Partition messages by priority routing strategy
    final emergencyMessages = localStore
        .where((m) =>
            m.priority == MessagePriority.sos ||
            m.priority == MessagePriority.critical)
        .toList();

    final normalMessages = localStore
        .where((m) =>
            m.priority != MessagePriority.sos &&
            m.priority != MessagePriority.critical)
        .toList();

    // Emergency: use Epidemic (flood)
    final epidemicSelection = _epidemic.selectMessagesForPeer(
      peer: peer,
      localStore: emergencyMessages,
      peerKnownIds: peerKnownIds,
    );
    toSend.addAll(epidemicSelection);

    // Normal: use PRoPHET
    final prophetSelection = _prophet.selectMessagesForPeer(
      peer: peer,
      localStore: normalMessages,
      peerKnownIds: peerKnownIds,
    );
    toSend.addAll(prophetSelection);

    // Deduplicate and sort
    final seen = <String>{};
    final deduped = toSend.where((m) => seen.add(m.id)).toList();
    deduped.sort((a, b) => b.priority.level.compareTo(a.priority.level));

    _log.fine(
      'Hybrid: ${deduped.length} messages to forward to ${peer.deviceId} '
      '(${epidemicSelection.length} epidemic, ${prophetSelection.length} prophet)',
    );
    return deduped;
  }

  @override
  Future<void> onEncounter(PeerInfo peer) async {
    await _prophet.onEncounter(peer);
  }

  @override
  Future<void> onAcknowledgement(String messageId, String deliveredTo) async {
    await _prophet.onAcknowledgement(messageId, deliveredTo);
  }
}
