import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/peer_role.dart';
import 'constants/ble_constants.dart';

/// BLE Scanner — discovers nearby MedMesh devices via GATT service UUID filtering.
///
/// Scans for devices advertising [BleConstants.meshServiceUuid] and emits
/// [PeerInfo] objects with the device's public key and role. No manual pairing
/// required — discovery is fully automatic.
///
/// Privacy: Only devices running MedMesh are discovered (UUID filter).
/// The advertisement packet contains only device metadata — no patient data.
class BleScanner {
  static final _log = Logger('BleScanner');

  final _discoveredPeersController = StreamController<PeerInfo>.broadcast();

  /// Emits a [PeerInfo] each time a new MedMesh peer is discovered
  Stream<PeerInfo> get discoveredPeers => _discoveredPeersController.stream;

  bool _isScanning = false;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  /// Start BLE scanning for MedMesh devices.
  /// [localDeviceId] is used to filter out self-advertisements.
  Future<void> startScanning({required String localDeviceId}) async {
    if (_isScanning) {
      _log.fine('Already scanning');
      return;
    }

    _log.info('Starting BLE scan for MedMesh devices');
    _isScanning = true;

    await FlutterBluePlus.startScan(
      withServices: [Guid(BleConstants.meshServiceUuid)],
      timeout: BleConstants.baseScanWindow,
      continuousUpdates: true,
    );

    _scanSubscription = FlutterBluePlus.scanResults.listen(
      (results) {
        for (final result in results) {
          if (result.rssi < BleConstants.minRssiThreshold) continue;
          _processScanResult(result, localDeviceId);
        }
      },
      onError: (e) => _log.warning('BLE scan error: $e'),
    );
  }

  /// Stop BLE scanning
  Future<void> stopScanning() async {
    if (!_isScanning) return;
    _log.info('Stopping BLE scan');
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    _isScanning = false;
  }

  void _processScanResult(ScanResult result, String localDeviceId) {
    // Parse manufacturer data if present (contains device metadata)
    final manufacturerData = result.advertisementData.manufacturerData;
    if (manufacturerData.isEmpty) return;

    // MedMesh manufacturer ID: 0xFFFF (development)
    final data = manufacturerData.values.firstOrNull;
    if (data == null || data.length < 3) return;

    try {
      final peer = _parsePeerFromAdvertisement(result, data);
      if (peer != null && peer.deviceId != localDeviceId) {
        _log.fine(
          'Discovered peer: ${peer.deviceId} (${peer.role.name}) '
          'RSSI: ${result.rssi}',
        );
        _discoveredPeersController.add(peer);
      }
    } catch (e) {
      _log.warning('Failed to parse advertisement from ${result.device.remoteId}: $e');
    }
  }

  PeerInfo? _parsePeerFromAdvertisement(ScanResult result, List<int> data) {
    // Minimal advertisement payload:
    // [role: 1 byte][protocolVersion: 1 byte][deviceId: 36 bytes UTF-8 UUID]
    // [signingPubKey: 32 bytes][encryptionPubKey: 32 bytes]
    if (data.length < 70) return null;

    final role = PeerRole.values[data[0].clamp(0, PeerRole.values.length - 1)];
    final protoVersion = data[1];
    final deviceId = utf8.decode(data.sublist(2, 38));
    final signingKey = Uint8List.fromList(data.sublist(38, 70));
    final encryptionKey = data.length >= 102
        ? Uint8List.fromList(data.sublist(70, 102))
        : Uint8List(32);

    return PeerInfo(
      deviceId: deviceId,
      role: role,
      publicKey: signingKey,
      protocolVersion: protoVersion,
      rssi: result.rssi,
      lastSeen: DateTime.now().toUtc(),
      encounterCount: 1,
      knownMessageIds: const {},
    );
  }

  bool get isScanning => _isScanning;

  Future<void> dispose() async {
    await stopScanning();
    await _discoveredPeersController.close();
  }
}
