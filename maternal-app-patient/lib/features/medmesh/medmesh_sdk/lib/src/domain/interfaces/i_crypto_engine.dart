import 'dart:typed_data';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/alert_payload.dart';

/// Cryptographic engine interface.
/// Provides all security operations needed by the MedMesh SDK.
abstract interface class ICryptoEngine {
  /// Encrypt [payload] using [recipientPublicKey] (X25519 ECDH + AES-GCM)
  /// Returns the encrypted blob as bytes
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List recipientPublicKey,
    required Uint8List senderPrivateKey,
    required Uint8List nonce,
  });

  /// Decrypt [ciphertext] using this device's private key
  /// Returns the plaintext bytes, or throws if verification fails
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required Uint8List senderPublicKey,
    required Uint8List recipientPrivateKey,
    required Uint8List nonce,
  });

  /// Sign [data] using Ed25519 [privateKey]
  /// Returns the 64-byte signature
  Future<Uint8List> sign({
    required Uint8List data,
    required Uint8List privateKey,
  });

  /// Verify Ed25519 [signature] on [data] using [publicKey]
  /// Returns true if valid, false otherwise
  Future<bool> verify({
    required Uint8List data,
    required Uint8List signature,
    required Uint8List publicKey,
  });

  /// Generate a secure random 96-bit (12 byte) nonce for AES-GCM
  Uint8List generateNonce();

  /// Compute SHA-256 hash of [data], returned as hex string
  String sha256Hex(Uint8List data);
}
