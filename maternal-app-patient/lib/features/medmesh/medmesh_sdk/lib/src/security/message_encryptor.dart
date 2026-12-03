import 'dart:typed_data';
import 'dart:convert';
import 'package:logging/logging.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/interfaces/i_crypto_engine.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import 'pki/device_identity.dart';
import 'pki/public_key_registry.dart';

/// Encrypts and signs outgoing [MeshMessage] instances.
///
/// Encryption flow:
///   1. Serialize [AlertPayload] → UTF-8 JSON
///   2. Generate fresh 12-byte nonce
///   3. Encrypt with recipient's X25519 public key (hybrid encryption)
///   4. Sign the encrypted payload with sender's Ed25519 private key
///   5. Attach signature + ephemeral public key to the [MeshMessage]
class MessageEncryptor {
  static final _log = Logger('MessageEncryptor');

  final ICryptoEngine _crypto;
  final DeviceIdentity _identity;
  final PublicKeyRegistry _keyRegistry;

  MessageEncryptor({
    required ICryptoEngine crypto,
    required DeviceIdentity identity,
    required PublicKeyRegistry keyRegistry,
  })  : _crypto = crypto,
        _identity = identity,
        _keyRegistry = keyRegistry;

  /// Encrypt and sign a message for the given destination device.
  /// [plaintext] should be the serialized [AlertPayload] JSON bytes.
  Future<MeshMessage> encryptMessage({
    required MeshMessage message,
    required Uint8List plaintext,
  }) async {
    final destId = message.destinationDeviceId;

    // Lookup recipient's X25519 public key
    final recipientEncryptionKey = _keyRegistry.getEncryptionKey(destId);
    if (recipientEncryptionKey == null) {
      throw StateError(
        'No encryption key registered for destination device: $destId',
      );
    }

    // Generate unique nonce for this message
    final nonce = _crypto.generateNonce();

    // Encrypt the plaintext payload
    final encryptedPayload = await _crypto.encrypt(
      plaintext: plaintext,
      recipientPublicKey: recipientEncryptionKey,
      senderPrivateKey: _identity.encryptionPrivateKey,
      nonce: nonce,
    );

    // Compute checksum over the encrypted payload
    final checksum = _crypto.sha256Hex(encryptedPayload);

    // Sign: [message_id_bytes | nonce | encrypted_payload_hash]
    final signingInput = _buildSigningInput(
      messageId: message.id,
      nonce: nonce,
      payloadHash: checksum,
    );
    final signature = await _crypto.sign(
      data: signingInput,
      privateKey: _identity.signingPrivateKey,
    );

    _log.fine('Encrypted message ${message.id} for device $destId');

    return message.copyWith(
      encryptedPayload: encryptedPayload,
      signature: signature,
      nonce: nonce,
      ephemeralPublicKey: _identity.encryptionPublicKey,
      payloadChecksum: checksum,
      state: MessageState.encrypted,
    );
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
