import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/encounter_record.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/routing_entry.dart';

/// Peer storage and encounter history repository interface.
abstract interface class IPeerStore {
  /// Save or update peer information
  Future<void> savePeer(PeerInfo peer);

  /// Find a peer by device ID
  Future<PeerInfo?> findPeerById(String deviceId);

  /// Return all known peers
  Future<List<PeerInfo>> getAllPeers();

  /// Record a new encounter with a peer
  Future<void> recordEncounter(EncounterRecord encounter);

  /// Return encounter history with a specific peer
  Future<List<EncounterRecord>> getEncounters(String peerDeviceId);

  /// Save a PRoPHET routing table entry
  Future<void> saveRoutingEntry(RoutingEntry entry);

  /// Get the delivery predictability for a destination device
  Future<RoutingEntry?> getRoutingEntry(String destinationDeviceId);

  /// Get all routing entries (for transitivity update)
  Future<List<RoutingEntry>> getAllRoutingEntries();

  /// Delete peers not seen within [maxAge]
  Future<int> pruneOldPeers(Duration maxAge);
}
