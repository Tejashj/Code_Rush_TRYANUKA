import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/peer_info.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import 'constants/ble_constants.dart';

/// Represents an active GATT connection session with a peer.
enum ConnectionState { connecting, connected, syncing, disconnecting, disconnected }

/// Manages a single BLE GATT connection to a peer for the handshake + sync session.
class PeerSession {
  static final _log = Logger('PeerSession');

  final BluetoothDevice device;
  final PeerInfo peerInfo;

  BluetoothCharacteristic? _transferChar;
  BluetoothCharacteristic? _ackChar;
  BluetoothCharacteristic? _inventoryChar;

  ConnectionState _state = ConnectionState.disconnected;
  ConnectionState get state => _state;
  bool get isConnected => _state == ConnectionState.connected || _state == ConnectionState.syncing;

  PeerSession({required this.device, required this.peerInfo});

  /// Establish GATT connection and discover services
  Future<bool> connect() async {
    if (_state != ConnectionState.disconnected) return false;

    _state = ConnectionState.connecting;
    _log.info('Connecting to peer: ${peerInfo.deviceId}');

    try {
      await device.connect(timeout: BleConstants.connectionTimeout);
      await device.requestMtu(BleConstants.targetMtu);

      final services = await device.discoverServices();
      final meshService = services.where((s) =>
          s.uuid.toString().toLowerCase() ==
          BleConstants.meshServiceUuid.toLowerCase()).firstOrNull;

      if (meshService == null) {
        _log.warning('MedMesh service not found on ${peerInfo.deviceId}');
        await disconnect();
        return false;
      }

      for (final char in meshService.characteristics) {
        final uuid = char.uuid.toString().toLowerCase();
        if (uuid == BleConstants.transferCharUuid.toLowerCase()) {
          _transferChar = char;
        } else if (uuid == BleConstants.ackCharUuid.toLowerCase()) {
          _ackChar = char;
        } else if (uuid == BleConstants.inventoryCharUuid.toLowerCase()) {
          _inventoryChar = char;
        }
      }

      _state = ConnectionState.connected;
      _log.info('Connected to peer: ${peerInfo.deviceId}');
      return true;
    } catch (e) {
      _log.warning('Connection failed to ${peerInfo.deviceId}: $e');
      _state = ConnectionState.disconnected;
      return false;
    }
  }

  /// Send a serialized message to this peer via the transfer characteristic
  Future<bool> sendMessage(Uint8List data) async {
    if (_transferChar == null || !isConnected) return false;

    try {
      // Chunk the data into MTU-sized pieces
      final chunkSize = BleConstants.targetMtu - 3; // 3 bytes ATT overhead
      for (var offset = 0; offset < data.length; offset += chunkSize) {
        final end = (offset + chunkSize).clamp(0, data.length);
        final chunk = data.sublist(offset, end);
        await _transferChar!.write(chunk, withoutResponse: false);
      }
      return true;
    } catch (e) {
      _log.warning('sendMessage failed to ${peerInfo.deviceId}: $e');
      return false;
    }
  }

  /// Read the peer's message inventory (bloom filter bytes)
  Future<Uint8List?> readInventory() async {
    if (_inventoryChar == null || !isConnected) return null;
    try {
      final data = await _inventoryChar!.read();
      return Uint8List.fromList(data);
    } catch (e) {
      _log.warning('readInventory failed: $e');
      return null;
    }
  }

  /// Write our message inventory to the peer
  Future<bool> writeInventory(Uint8List bloomFilter) async {
    if (_inventoryChar == null || !isConnected) return false;
    try {
      await _inventoryChar!.write(bloomFilter.toList());
      return true;
    } catch (e) {
      _log.warning('writeInventory failed: $e');
      return false;
    }
  }

  /// Send ACK for a delivered message
  Future<bool> sendAck(String messageId) async {
    if (_ackChar == null || !isConnected) return false;
    try {
      await _ackChar!.write(utf8.encode(messageId));
      return true;
    } catch (e) {
      _log.warning('sendAck failed: $e');
      return false;
    }
  }

  /// Disconnect from the peer
  Future<void> disconnect() async {
    _state = ConnectionState.disconnecting;
    try {
      await device.disconnect();
    } catch (_) {}
    _state = ConnectionState.disconnected;
    _log.info('Disconnected from peer: ${peerInfo.deviceId}');
  }
}
