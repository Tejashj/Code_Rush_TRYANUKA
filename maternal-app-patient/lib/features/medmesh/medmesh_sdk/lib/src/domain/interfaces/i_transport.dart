import 'dart:typed_data';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';

/// Transport layer interface.
/// Implementations: BleTransport, WifiAwareTransport (future), TcpTransport (test).
abstract interface class ITransport {
  /// Stream of discovered peers
  Stream<PeerInfo> get peerDiscoveryStream;

  /// Stream of raw received data frames: (sourceDeviceId, data)
  Stream<(String, Uint8List)> get receivedDataStream;

  /// Start advertising this device's presence to nearby peers
  Future<void> startAdvertising(PeerInfo localDeviceInfo);

  /// Stop advertising
  Future<void> stopAdvertising();

  /// Start scanning for nearby MedMesh devices
  Future<void> startScanning();

  /// Stop scanning
  Future<void> stopScanning();

  /// Send binary data to a specific peer
  /// Returns true if data was delivered to the transport layer
  Future<bool> sendData(String peerDeviceId, Uint8List data);

  /// Connect to a specific peer for a synchronization session
  Future<bool> connect(String peerDeviceId);

  /// Disconnect from a peer
  Future<void> disconnect(String peerDeviceId);

  /// Returns true if this transport is currently available
  bool get isAvailable;

  /// Dispose and clean up all resources
  Future<void> dispose();
}
