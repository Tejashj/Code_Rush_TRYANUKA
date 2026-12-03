import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_routing_strategy.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_peer_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/routing_entry.dart';

/// PRoPHET (Probabilistic Routing Protocol using History of Encounters and Transitivity).
///
/// Each node maintains a delivery predictability P(a,b) ∈ [0,1] for each
/// known destination b. This is updated on encounter, aged over time,
/// and propagated transitively through the network.
///
/// Routing decision: Forward message to peer if peer's P(peer, dest) > our P(us, dest).
///
/// Reference: A. Lindgren et al., "PROPHET: A Probabilistic Routing Protocol
/// for Intermittently Connected Networks" (2004).
class ProphetRouting implements IRoutingStrategy {
  static final _log = Logger('ProphetRouting');

  final IPeerStore _peerStore;

  // PRoPHET parameters
  /// Initial delivery predictability on direct encounter
  static const double _p0 = 0.75;

  /// Aging constant (per aging interval)
  static const double _gamma = 0.98;

  ProphetRouting({required IPeerStore peerStore}) : _peerStore = peerStore;

  @override
  String get algorithmName => 'PRoPHET';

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

      // Always deliver directly
      if (message.destinationDeviceId == peer.deviceId) {
        toSend.add(message);
      }

      // PRoPHET: forward if peer has higher delivery predictability
      // (predictability comparison is done asynchronously in routing engine)
      // For now, include message as candidate — routing engine will filter
      toSend.add(message);
    }

    // Deduplicate
    final seen = <String>{};
    final deduped = toSend.where((m) => seen.add(m.id)).toList();
    deduped.sort((a, b) => b.priority.level.compareTo(a.priority.level));

    _log.fine(
      'PRoPHET: ${deduped.length} candidate messages for ${peer.deviceId}',
    );
    return deduped;
  }

  /// Update delivery predictability after a direct encounter with [peer].
  /// P(a,b) = P(a,b)_old + (1 - P(a,b)_old) * P_INIT
  @override
  Future<void> onEncounter(PeerInfo peer) async {
    final existing = await _peerStore.getRoutingEntry(peer.deviceId);
    final oldP = existing?.deliveryPredictability ?? 0.0;
    final newP = oldP + (1 - oldP) * _p0;

    final entry = RoutingEntry(
      destinationDeviceId: peer.deviceId,
      deliveryPredictability: newP.clamp(0.0, 1.0),
      lastUpdated: DateTime.now().toUtc(),
      encounterCount: (existing?.encounterCount ?? 0) + 1,
    );
    await _peerStore.saveRoutingEntry(entry);

    _log.fine(
      'Updated P(self,${peer.deviceId}): ${oldP.toStringAsFixed(3)} → ${newP.toStringAsFixed(3)}',
    );
  }

  /// Returns our current delivery predictability to [destinationDeviceId]
  Future<double> getPredictability(String destinationDeviceId) async {
    final entry = await _peerStore.getRoutingEntry(destinationDeviceId);
    if (entry == null) return 0.0;

    // Age the predictability based on elapsed time
    final hoursSinceUpdate =
        DateTime.now().toUtc().difference(entry.lastUpdated).inHours;
    final aged = entry.deliveryPredictability *
        (_gamma * hoursSinceUpdate).clamp(0.0, 1.0);
    return aged;
  }

  @override
  Future<void> onAcknowledgement(String messageId, String deliveredTo) async {
    // No state change needed for ACK in PRoPHET
  }
}
