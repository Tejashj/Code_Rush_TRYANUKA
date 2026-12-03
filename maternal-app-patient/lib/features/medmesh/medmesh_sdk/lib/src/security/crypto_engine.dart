import 'dart:math';
import 'dart:typed_data';
import 'dart:convert';
import 'package:cryptography/cryptography.dart' as cry;
import 'package:crypto/crypto.dart' as crypto;
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_crypto_engine.dart';

/// Production implementation of [ICryptoEngine].
///
/// Cryptographic design:
/// - **Key exchange**: X25519 ECDH for ephemeral shared secret derivation
/// - **Encryption**: AES-256-GCM (AEAD — provides confidentiality + integrity)
/// - **Signing**: Ed25519 (fast, secure, 64-byte signatures)
/// - **Hashing**: SHA-256 for checksum / integrity verification
///
/// Hybrid encryption flow (for asymmetric message encryption):
///   1. Generate ephemeral X25519 keypair
///   2. ECDH with recipient's static X25519 public key → shared secret
///   3. HKDF-SHA256 to derive 256-bit AES key from shared secret
///   4. AES-256-GCM encrypt plaintext with derived key + nonce
///   5. Prepend ephemeral public key to ciphertext
///   6. Ed25519 sign the ciphertext
class CryptoEngine implements ICryptoEngine {
  static final _log = Logger('CryptoEngine');

  final cry.AesGcm _aesgcm = cry.AesGcm.with256bits();
  final cry.X25519 _x25519 = cry.X25519();
  final cry.Ed25519 _ed25519 = cry.Ed25519();
  final cry.Hkdf _hkdf = cry.Hkdf(
    hmac: cry.Hmac.sha256(),
    outputLength: 32,
  );

  final Random _random = Random.secure();

  @override
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List recipientPublicKey,
    required Uint8List senderPrivateKey,
    required Uint8List nonce,
  }) async {
    try {
      // Step 1: Generate ephemeral X25519 keypair for this message
      final ephemeralKeyPair = await _x25519.newKeyPair();
      final ephemeralPubKey = await ephemeralKeyPair.extractPublicKey();

      // Step 2: Convert recipient's X25519 public key
      final recipientPub = cry.SimplePublicKey(
        recipientPublicKey.toList(),
        type: cry.KeyPairType.x25519,
      );

      // Step 3: ECDH shared secret
      final sharedSecret = await _x25519.sharedSecretKey(
        keyPair: ephemeralKeyPair,
        remotePublicKey: recipientPub,
      );

      // Step 4: Derive 256-bit AES key via HKDF
      final aesKey = await _hkdf.deriveKey(
        secretKey: sharedSecret,
        nonce: nonce.toList(),
        info: utf8.encode('medmesh-aes-key'),
      );

      // Step 5: AES-256-GCM encrypt
      final secretBox = await _aesgcm.encrypt(
        plaintext.toList(),
        secretKey: aesKey,
        nonce: nonce.toList(),
      );

      // Step 6: Compose output: [ephemeralPubKey (32) | nonce (12) | ciphertext + MAC]
      final ephemeralPubBytes = Uint8List.fromList(ephemeralPubKey.bytes);
      final output = Uint8List(
        32 + 12 + secretBox.cipherText.length + secretBox.mac.bytes.length,
      );
      output.setRange(0, 32, ephemeralPubBytes);
      output.setRange(32, 44, nonce);
      output.setRange(44, 44 + secretBox.cipherText.length, secretBox.cipherText);
      output.setRange(
        44 + secretBox.cipherText.length,
        output.length,
        secretBox.mac.bytes,
      );

      _log.fine('Encrypted ${plaintext.length} bytes → ${output.length} bytes');
      return output;
    } catch (e, st) {
      _log.severe('Encryption failed', e, st);
      rethrow;
    }
  }

  @override
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required Uint8List senderPublicKey,
    required Uint8List recipientPrivateKey,
    required Uint8List nonce,
  }) async {
    try {
      if (ciphertext.length < 44 + 16) {
        throw const FormatException('Ciphertext too short');
      }

      // Parse: [ephemeralPubKey (32) | nonce (12) | ciphertext | MAC (16)]
      final ephemeralPubBytes = ciphertext.sublist(0, 32);
      final embeddedNonce = ciphertext.sublist(32, 44);
      final encryptedData = ciphertext.sublist(44, ciphertext.length - 16);
      final macBytes = ciphertext.sublist(ciphertext.length - 16);

      // Step 1: Reconstruct ephemeral public key
      final ephemeralPub = cry.SimplePublicKey(
        ephemeralPubBytes.toList(),
        type: cry.KeyPairType.x25519,
      );

      // Step 2: Reconstruct recipient private key
      final recipientKP = cry.SimpleKeyPairData(
        recipientPrivateKey.toList(),
        publicKey: cry.SimplePublicKey([], type: cry.KeyPairType.x25519),
        type: cry.KeyPairType.x25519,
      );

      // Step 3: ECDH shared secret
      final sharedSecret = await _x25519.sharedSecretKey(
        keyPair: recipientKP,
        remotePublicKey: ephemeralPub,
      );

      // Step 4: Derive AES key
      final aesKey = await _hkdf.deriveKey(
        secretKey: sharedSecret,
        nonce: embeddedNonce.toList(),
        info: utf8.encode('medmesh-aes-key'),
      );

      // Step 5: Decrypt
      final secretBox = cry.SecretBox(
        encryptedData.toList(),
        nonce: embeddedNonce.toList(),
        mac: cry.Mac(macBytes.toList()),
      );

      final plaintext = await _aesgcm.decrypt(secretBox, secretKey: aesKey);

      _log.fine('Decrypted ${ciphertext.length} bytes → ${plaintext.length} bytes');
      return Uint8List.fromList(plaintext);
    } catch (e, st) {
      _log.severe('Decryption failed', e, st);
      rethrow;
    }
  }

  @override
  Future<Uint8List> sign({
    required Uint8List data,
    required Uint8List privateKey,
  }) async {
    try {
      final keyPair = cry.SimpleKeyPairData(
        privateKey.toList(),
        publicKey: cry.SimplePublicKey([], type: cry.KeyPairType.ed25519),
        type: cry.KeyPairType.ed25519,
      );
      final signature = await _ed25519.sign(data.toList(), keyPair: keyPair);
      return Uint8List.fromList(signature.bytes);
    } catch (e, st) {
      _log.severe('Signing failed', e, st);
      rethrow;
    }
  }

  @override
  Future<bool> verify({
    required Uint8List data,
    required Uint8List signature,
    required Uint8List publicKey,
  }) async {
    try {
      final pub = cry.SimplePublicKey(
        publicKey.toList(),
        type: cry.KeyPairType.ed25519,
      );
      final sig = cry.Signature(signature.toList(), publicKey: pub);
      return await _ed25519.verify(data.toList(), signature: sig);
    } catch (e, st) {
      _log.warning('Signature verification failed', e, st);
      return false;
    }
  }

  @override
  Uint8List generateNonce() {
    final nonce = Uint8List(12);
    for (int i = 0; i < 12; i++) {
      nonce[i] = _random.nextInt(256);
    }
    return nonce;
  }

  @override
  String sha256Hex(Uint8List data) {
    final digest = crypto.sha256.convert(data);
    return digest.toString();
  }
}
