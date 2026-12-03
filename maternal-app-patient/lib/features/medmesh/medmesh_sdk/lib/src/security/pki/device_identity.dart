import 'dart:typed_data';
import 'dart:convert';
import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';
import '../key_pair_manager.dart';

/// Represents the complete cryptographic identity of a device.
///
/// Encapsulates all key material needed for:
/// - Signing outgoing messages (Ed25519 private key)
/// - Decrypting incoming messages (X25519 private key)
/// - Distributing to peers for encryption (X25519 public key)
/// - Distributing to peers for signature verification (Ed25519 public key)
class DeviceIdentity {
  static final _log = Logger('DeviceIdentity');

  /// Unique, stable device identifier (UUID v4) — not tied to patient identity
  final String deviceId;

  /// Ed25519 private key (32 bytes) — used for signing outgoing messages
  final Uint8List signingPrivateKey;

  /// Ed25519 public key (32 bytes) — shared with peers for signature verification
  final Uint8List signingPublicKey;

  /// X25519 private key (32 bytes) — used for ECDH decryption
  final Uint8List encryptionPrivateKey;

  /// X25519 public key (32 bytes) — shared with peers for message encryption
  final Uint8List encryptionPublicKey;

  /// Timestamp when this identity was created
  final DateTime createdAt;

  DeviceIdentity({
    required this.deviceId,
    required this.signingPrivateKey,
    required this.signingPublicKey,
    required this.encryptionPrivateKey,
    required this.encryptionPublicKey,
    required this.createdAt,
  });

  /// Generate a fresh device identity with new keypairs
  static Future<DeviceIdentity> generate() async {
    _log.info('Generating new DeviceIdentity');
    final manager = KeyPairManager();
    final signingKP = await manager.generateSigningKeyPair();
    final encryptionKP = await manager.generateEncryptionKeyPair();
    return DeviceIdentity(
      deviceId: const Uuid().v4(),
      signingPrivateKey: signingKP.privateKey,
      signingPublicKey: signingKP.publicKey,
      encryptionPrivateKey: encryptionKP.privateKey,
      encryptionPublicKey: encryptionKP.publicKey,
      createdAt: DateTime.now().toUtc(),
    );
  }

  /// Serialize to JSON for storage (private keys will be encrypted before storage)
  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'signingPrivateKey': base64Encode(signingPrivateKey),
        'signingPublicKey': base64Encode(signingPublicKey),
        'encryptionPrivateKey': base64Encode(encryptionPrivateKey),
        'encryptionPublicKey': base64Encode(encryptionPublicKey),
        'createdAt': createdAt.toIso8601String(),
      };

  factory DeviceIdentity.fromJson(Map<String, dynamic> json) => DeviceIdentity(
        deviceId: json['deviceId'] as String,
        signingPrivateKey: base64Decode(json['signingPrivateKey'] as String),
        signingPublicKey: base64Decode(json['signingPublicKey'] as String),
        encryptionPrivateKey:
            base64Decode(json['encryptionPrivateKey'] as String),
        encryptionPublicKey:
            base64Decode(json['encryptionPublicKey'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
