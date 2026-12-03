import 'dart:typed_data';
import 'dart:convert';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_crypto_engine.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'pki/device_identity.dart';
import 'pki/public_key_registry.dart';
import 'nonce_manager.dart';

/// Result of a message decryption operation
class DecryptionResult {
  final bool success;
  final Uint8List? plaintext;
  final String? errorReason;

  const DecryptionResult.success(this.plaintext)
      : success = true,
        errorReason = null;

  const DecryptionResult.failure(String reason)
      : success = false,
        plaintext = null,
        errorReason = reason;
}

/// Verifies and decrypts incoming [MeshMessage] instances.
///
/// Decryption flow (reverse of MessageEncryptor):
///   1. Validate nonce + timestamp (replay prevention)
///   2. Verify SHA-256 checksum of encrypted payload (integrity)
///   3. Verify Ed25519 signature (authentication)
///   4. Decrypt ciphertext with recipient's X25519 private key
///   5. Return plaintext [AlertPayload] bytes
class MessageDecryptor {
  static final _log = Logger('MessageDecryptor');

  final ICryptoEngine _crypto;
  final DeviceIdentity _identity;
  final PublicKeyRegistry _keyRegistry;
  final NonceManager _nonceManager;

  MessageDecryptor({
    required ICryptoEngine crypto,
    required DeviceIdentity identity,
    required PublicKeyRegistry keyRegistry,
    required NonceManager nonceManager,
  })  : _crypto = crypto,
        _identity = identity,
        _keyRegistry = keyRegistry,
        _nonceManager = nonceManager;

  /// Verify and decrypt an incoming message.
  /// Only the final destination device can successfully decrypt.
  Future<DecryptionResult> decryptMessage(MeshMessage message) async {
    // 1. Replay prevention
    final isNonceFresh = await _nonceManager.validate(
      nonce: message.nonce,
      messageTimestamp: message.createdAt,
    );
    if (!isNonceFresh) {
      return const DecryptionResult.failure('Replay attack: nonce reused or expired');
    }

    // 2. Checksum integrity check
    final actualChecksum = _crypto.sha256Hex(message.encryptedPayload);
    if (actualChecksum != message.payloadChecksum) {
      _log.warning('Checksum mismatch for message ${message.id}');
      return const DecryptionResult.failure('Payload integrity check failed');
    }

    // 3. Signature verification
    final senderSigningKey = _keyRegistry.getSigningKey(message.sourceDeviceId);
    if (senderSigningKey == null) {
      return DecryptionResult.failure(
        'Unknown sender: no signing key for ${message.sourceDeviceId}',
      );
    }

    final signingInput = _buildSigningInput(
      messageId: message.id,
      nonce: message.nonce,
      payloadHash: message.payloadChecksum,
    );
    final isValidSignature = await _crypto.verify(
      data: signingInput,
      signature: message.signature,
      publicKey: senderSigningKey,
    );
    if (!isValidSignature) {
      _log.warning('Invalid signature for message ${message.id}');
      return const DecryptionResult.failure('Signature verification failed');
    }

    // 4. Decrypt
    try {
      final plaintext = await _crypto.decrypt(
        ciphertext: message.encryptedPayload,
        senderPublicKey: message.ephemeralPublicKey,
        recipientPrivateKey: _identity.encryptionPrivateKey,
        nonce: message.nonce,
      );
      _log.info('Successfully decrypted message ${message.id}');
      return DecryptionResult.success(plaintext);
    } catch (e) {
      _log.severe('Decryption failed for message ${message.id}: $e');
      return DecryptionResult.failure('Decryption failed: $e');
    }
  }

  Uint8List _buildSigningInput({
    required String messageId,
    required Uint8List nonce,
    required String payloadHash,
  }) {
    final idBytes = utf8.encode(messageId);
    final hashBytes = utf8.encode(payloadHash);
    final output = Uint8List(idBytes.length + nonce.length + hashBytes.length);
    output.setRange(0, idBytes.length, idBytes);
    output.setRange(idBytes.length, idBytes.length + nonce.length, nonce);
    output.setRange(
        idBytes.length + nonce.length, output.length, hashBytes);
    return output;
  }
}
