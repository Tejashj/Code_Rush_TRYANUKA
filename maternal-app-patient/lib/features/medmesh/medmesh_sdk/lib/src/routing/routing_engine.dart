import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_routing_strategy.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_message_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_peer_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/routing_algorithm.dart';
import 'strategies/epidemic_routing.dart';
import 'strategies/spray_and_wait.dart';
import 'strategies/prophet_routing.dart';
import 'strategies/hybrid_routing.dart';

/// Top-level routing orchestrator.
///
/// Manages the selected [IRoutingStrategy] and coordinates with the
/// message store to select, forward, and update message state.
///
/// The routing strategy is fully pluggable — change [currentAlgorithm]
/// at runtime to switch between routing strategies without restarting.
class RoutingEngine {
  static final _log = Logger('RoutingEngine');

  final IMessageStore _messageStore;
  final IPeerStore _peerStore;

  IRoutingStrategy _strategy;
  RoutingAlgorithm _currentAlgorithm;

  RoutingEngine({
    required IMessageStore messageStore,
    required IPeerStore peerStore,
    RoutingAlgorithm initialAlgorithm = RoutingAlgorithm.hybrid,
  })  : _messageStore = messageStore,
        _peerStore = peerStore,
        _currentAlgorithm = initialAlgorithm,
        _strategy = _buildStrategy(
          initialAlgorithm,
          peerStore: peerStore,
        );

  RoutingAlgorithm get currentAlgorithm => _currentAlgorithm;

  /// Switch the routing algorithm at runtime
  void setAlgorithm(RoutingAlgorithm algorithm) {
    if (algorithm == _currentAlgorithm) return;
    _currentAlgorithm = algorithm;
    _strategy = _buildStrategy(algorithm, peerStore: _peerStore);
    _log.info('Routing algorithm changed to: ${_strategy.algorithmName}');
  }

  /// Select messages to forward to [peer] based on the current routing strategy.
  Future<List<MeshMessage>> selectMessagesForPeer(PeerInfo peer) async {
    final allMessages = await _messageStore.findRoutable();
    final peerKnownIds = peer.knownMessageIds;

    return _strategy.selectMessagesForPeer(
      peer: peer,
      localStore: allMessages,
      peerKnownIds: peerKnownIds,
    );
  }

  /// Called after a successful encounter with [peer].
  /// Updates routing state (PRoPHET predictabilities, etc.)
  Future<void> onEncounter(PeerInfo peer) async {
    await _strategy.onEncounter(peer);
  }

  /// Called when a delivery ACK is received
  Future<void> onAcknowledgement(String messageId, String deliveredTo) async {
    await _strategy.onAcknowledgement(messageId, deliveredTo);
  }

  static IRoutingStrategy _buildStrategy(
    RoutingAlgorithm algorithm, {
    required IPeerStore peerStore,
  }) {
    return switch (algorithm) {
      RoutingAlgorithm.epidemic => EpidemicRouting(),
      RoutingAlgorithm.sprayAndWait => SprayAndWaitRouting(),
      RoutingAlgorithm.prophet => ProphetRouting(peerStore: peerStore),
      RoutingAlgorithm.hybrid => HybridRouting(peerStore: peerStore),
      RoutingAlgorithm.flood => EpidemicRouting(), // same as epidemic
      _ => HybridRouting(peerStore: peerStore),
    };
  }
}
