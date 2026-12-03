import 'dart:typed_data';
import 'package:cryptography/cryptography.dart' as cry;
import 'package:logging/logging.dart';

/// Manages Ed25519 + X25519 keypairs for a device.
///
/// Each device has two keypairs:
/// - **Ed25519**: for signing messages (authentication)
/// - **X25519**: for key exchange (encryption via ECDH)
///
/// Keys are generated once on first launch and persisted in encrypted storage.
class KeyPairManager {
  static final _log = Logger('KeyPairManager');

  final cry.Ed25519 _ed25519 = cry.Ed25519();
  final cry.X25519 _x25519 = cry.X25519();

  /// Generate a new Ed25519 keypair for signing
  Future<({Uint8List privateKey, Uint8List publicKey})>
      generateSigningKeyPair() async {
    _log.info('Generating Ed25519 signing keypair');
    final keyPair = await _ed25519.newKeyPair();
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final publicKey = await keyPair.extractPublicKey();
    return (
      privateKey: Uint8List.fromList(privateKeyBytes),
      publicKey: Uint8List.fromList(publicKey.bytes),
    );
  }

  /// Generate a new X25519 keypair for ECDH key exchange (encryption)
  Future<({Uint8List privateKey, Uint8List publicKey})>
      generateEncryptionKeyPair() async {
    _log.info('Generating X25519 encryption keypair');
    final keyPair = await _x25519.newKeyPair();
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final publicKey = await keyPair.extractPublicKey();
    return (
      privateKey: Uint8List.fromList(privateKeyBytes),
      publicKey: Uint8List.fromList(publicKey.bytes),
    );
  }

  /// Derive the X25519 public key from a private key
  Future<Uint8List> deriveEncryptionPublicKey(Uint8List privateKey) async {
    final keyPair = cry.SimpleKeyPairData(
      privateKey.toList(),
      publicKey: cry.SimplePublicKey([], type: cry.KeyPairType.x25519),
      type: cry.KeyPairType.x25519,
    );
    final pub = await keyPair.extractPublicKey();
    return Uint8List.fromList(pub.bytes);
  }

  /// Derive the Ed25519 public key from a private key
  Future<Uint8List> deriveSigningPublicKey(Uint8List privateKey) async {
    final keyPair = cry.SimpleKeyPairData(
      privateKey.toList(),
      publicKey: cry.SimplePublicKey([], type: cry.KeyPairType.ed25519),
      type: cry.KeyPairType.ed25519,
    );
    final pub = await keyPair.extractPublicKey();
    return Uint8List.fromList(pub.bytes);
  }
}
