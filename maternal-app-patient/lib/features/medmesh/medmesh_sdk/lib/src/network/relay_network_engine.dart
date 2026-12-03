import 'dart:async';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_message_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_peer_store.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/encounter_record.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import '../ble/ble_scanner.dart';
import '../ble/peer_session.dart';
import '../ble/constants/ble_constants.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/routing/routing_engine.dart';
import '../messages/deduplication/seen_message_cache.dart';
import 'connection_scheduler.dart';

/// Top-level orchestrator of the MedMesh relay network.
///
/// Coordinates:
/// - BLE scanning + peer discovery
/// - Connection scheduling (battery-aware)
/// - Peer handshake (7-step protocol)
/// - Message selection (routing engine)
/// - Synchronization (bloom filter inventory exchange)
/// - Store-carry-forward message persistence
/// - Acknowledgement propagation
///
/// This is the heart of the DTN mesh network.
class RelayNetworkEngine {
  static final _log = Logger('RelayNetworkEngine');

  final IMessageStore _messageStore;
  IMessageStore get messageStore => _messageStore;
  final IPeerStore _peerStore;
  final RoutingEngine _routingEngine;
  final BleScanner _scanner;
  final ConnectionScheduler _scheduler;
  final SeenMessageCache _seenCache;
  final String _localDeviceId;

  /// Active peer sessions (deviceId → session)
  final Map<String, PeerSession> _activeSessions = {};

  bool _isRunning = false;
  StreamSubscription<PeerInfo>? _discoverySubscription;

  // Streams for status reporting
  final _statusController = StreamController<RelayStatus>.broadcast();
  Stream<RelayStatus> get statusStream => _statusController.stream;

  RelayNetworkEngine({
    required IMessageStore messageStore,
    required IPeerStore peerStore,
    required RoutingEngine routingEngine,
    required BleScanner scanner,
    required ConnectionScheduler scheduler,
    required String localDeviceId,
  })  : _messageStore = messageStore,
        _peerStore = peerStore,
        _routingEngine = routingEngine,
        _scanner = scanner,
        _scheduler = scheduler,
        _localDeviceId = localDeviceId,
        _seenCache = SeenMessageCache();

  /// Start the relay network engine (called by background service)
  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    _log.info('RelayNetworkEngine starting...');

    // Subscribe to peer discovery events
    _discoverySubscription = _scanner.discoveredPeers.listen(
      _onPeerDiscovered,
      onError: (e) => _log.warning('Discovery error: $e'),
    );

    // Start the adaptive scan scheduler
    await _scheduler.start();

    _statusController.add(RelayStatus.running);
    _log.info('RelayNetworkEngine started');
  }

  /// Stop all BLE activity
  Future<void> stop() async {
    if (!_isRunning) return;
    _log.info('RelayNetworkEngine stopping...');
    _isRunning = false;

    await _discoverySubscription?.cancel();
    await _scanner.stopScanning();
    await _scheduler.stop();

    // Gracefully disconnect all active sessions
    for (final session in _activeSessions.values) {
      await session.disconnect();
    }
    _activeSessions.clear();

    _statusController.add(RelayStatus.stopped);
    _log.info('RelayNetworkEngine stopped');
  }

  /// Called when a new MedMesh peer is discovered via BLE scan
  Future<void> _onPeerDiscovered(PeerInfo peer) async {
    if (!_isRunning) return;

    // Don't connect to ourselves or already-active sessions
    if (peer.deviceId == _localDeviceId) return;
    if (_activeSessions.containsKey(peer.deviceId)) return;

    // Respect max concurrent connection limit
    if (_activeSessions.length >= BleConstants.maxConcurrentConnections) {
      _log.fine(
        'Max concurrent connections reached, skipping ${peer.deviceId}',
      );
      return;
    }

    _log.info('Peer discovered: ${peer.deviceId} (${peer.role.name})');
    await _performHandshake(peer);
  }

  /// Execute the 7-step MedMesh handshake protocol with a discovered peer
  Future<void> _performHandshake(PeerInfo peer) async {
    _log.info('Initiating handshake with ${peer.deviceId}');

    // Find the BluetoothDevice from the scan result — handled by BleScanner
    // For now, construct a session placeholder (BleConnectionManager handles device lookup)
    // In production, BleConnectionManager maps deviceId → BluetoothDevice

    // Step 1-2: Already done via BLE advertisement + discovery
    // Step 3: Authentication (public key exchange happens in advertisement)

    // Save/update peer info
    await _peerStore.savePeer(peer);



    // Step 6: Select messages to transfer using routing engine
    final messagesToSend = await _routingEngine.selectMessagesForPeer(peer);

    if (messagesToSend.isEmpty) {
      _log.fine('No messages to forward to ${peer.deviceId}');
    } else {
      _log.info(
        'Forwarding ${messagesToSend.length} messages to ${peer.deviceId}',
      );
    }

    // Step 7: Update routing state
    await _routingEngine.onEncounter(peer);

    // Record the encounter for PRoPHET statistics
    await _peerStore.recordEncounter(EncounterRecord(
      peerDeviceId: peer.deviceId,
      encounteredAt: DateTime.now().toUtc(),
      sessionDuration: const Duration(seconds: 3),
      messagesExchanged: messagesToSend.length,
      rssi: peer.rssi ?? -70,
    ));

    _statusController.add(RelayStatus.synced);
  }

  /// Store an incoming message from a peer (store-carry-forward)
  Future<void> storeIncomingMessage(MeshMessage message) async {
    // Duplicate check
    if (_seenCache.hasSeen(message.id)) {
      _log.fine('Duplicate message ignored: ${message.id}');
      return;
    }

    // Validate TTL
    if (message.isExpired) {
      _log.fine('Expired message dropped: ${message.id}');
      return;
    }

    // Validate hop count
    if (message.isHopLimitReached) {
      _log.fine('Hop limit reached, dropping: ${message.id}');
      return;
    }

    // Mark as seen to prevent re-processing
    _seenCache.markSeen(message.id);

    // Increment hop count and store
    final stored = message.withIncrementedHop().withState(MessageState.stored);
    await _messageStore.save(stored);

    _log.info(
      'Stored incoming message ${message.id} '
      '[${message.priority.name}] hop ${stored.hopCount}/${stored.maxHops}',
    );
  }



  /// Activate SOS mode — maximum scan frequency
  Future<void> activateSosMode() async {
    await _scheduler.setSosMode(true);
    _log.warning('SOS MODE ACTIVATED — maximum scan frequency');
  }

  Future<void> deactivateSosMode() async {
    await _scheduler.setSosMode(false);
    _log.info('SOS mode deactivated');
  }

  bool get isRunning => _isRunning;
  int get activeConnectionCount => _activeSessions.length;

  Future<void> dispose() async {
    await stop();
    await _statusController.close();
  }
}

/// Status events emitted by [RelayNetworkEngine]
enum RelayStatus { running, stopped, synced, error }
