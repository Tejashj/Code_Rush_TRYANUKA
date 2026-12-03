import 'dart:typed_data';
import 'dart:convert';
import 'package:logging/logging.dart';

/// Local registry of known peer public keys.
///
/// Relays and doctors register their public keys here so that messages
/// can be encrypted to them. This registry is populated during the
/// BLE handshake when peers exchange capabilities.
///
/// Keys stored here are ONLY public keys — no private key ever leaves its device.
class PublicKeyRegistry {
  static final _log = Logger('PublicKeyRegistry');

  /// deviceId → {signingPublicKey, encryptionPublicKey}
  final Map<String, ({Uint8List signing, Uint8List encryption})> _registry = {};

  /// Register a peer's public keys
  void register({
    required String deviceId,
    required Uint8List signingPublicKey,
    required Uint8List encryptionPublicKey,
  }) {
    _registry[deviceId] = (
      signing: signingPublicKey,
      encryption: encryptionPublicKey,
    );
    _log.fine('Registered public key for device: $deviceId');
  }

  /// Get the encryption (X25519) public key for a device
  Uint8List? getEncryptionKey(String deviceId) =>
      _registry[deviceId]?.encryption;

  /// Get the signing (Ed25519) public key for a device
  Uint8List? getSigningKey(String deviceId) => _registry[deviceId]?.signing;

  /// Returns true if we have both public keys for this device
  bool hasKeysFor(String deviceId) => _registry.containsKey(deviceId);

  /// Returns all registered device IDs
  Set<String> get knownDevices => _registry.keys.toSet();

  /// Remove a device's keys (e.g., when device is no longer trusted)
  void remove(String deviceId) {
    _registry.remove(deviceId);
    _log.fine('Removed public key for device: $deviceId');
  }

  /// Export registry for persistence (only public keys)
  Map<String, dynamic> toJson() => _registry.map(
        (id, keys) => MapEntry(id, {
          'signing': base64Encode(keys.signing),
          'encryption': base64Encode(keys.encryption),
        }),
      );

  /// Load registry from persisted JSON
  void loadFromJson(Map<String, dynamic> json) {
    for (final entry in json.entries) {
      final keys = entry.value as Map<String, dynamic>;
      _registry[entry.key] = (
        signing: base64Decode(keys['signing'] as String),
        encryption: base64Decode(keys['encryption'] as String),
      );
    }
    _log.info('Loaded ${_registry.length} device keys from storage');
  }
}
