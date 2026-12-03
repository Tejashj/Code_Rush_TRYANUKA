import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Persisted desktop gateway cryptographic identity matching `medmesh_sdk`
/// (`DeviceIdentity` Ed25519 + X25519 key material).
class DesktopDeviceIdentity {
  final String deviceId;
  final String role;
  final String phcLabel;
  final String signingPublicKeyBase64;
  final String signingPrivateKeyBase64;
  final String encryptionPublicKeyBase64;
  final String encryptionPrivateKeyBase64;
  final DateTime createdAt;

  const DesktopDeviceIdentity({
    required this.deviceId,
    this.role = 'doctor_phc_gateway',
    this.phcLabel = 'Thirthahalli PHC Command Desk',
    required this.signingPublicKeyBase64,
    required this.signingPrivateKeyBase64,
    required this.encryptionPublicKeyBase64,
    required this.encryptionPrivateKeyBase64,
    required this.createdAt,
  });

  String get shortFingerprint {
    final clean = signingPublicKeyBase64.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (clean.length < 12) return clean;
    return '${clean.substring(0, 6)}:${clean.substring(6, 12)}';
  }

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'role': role,
        'phcLabel': phcLabel,
        'signingPublicKey': signingPublicKeyBase64,
        'signingPrivateKey': signingPrivateKeyBase64,
        'encryptionPublicKey': encryptionPublicKeyBase64,
        'encryptionPrivateKey': encryptionPrivateKeyBase64,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DesktopDeviceIdentity.fromJson(Map<String, dynamic> json) {
    return DesktopDeviceIdentity(
      deviceId: json['deviceId'] as String,
      role: (json['role'] as String?) ?? 'doctor_phc_gateway',
      phcLabel: (json['phcLabel'] as String?) ?? 'Thirthahalli PHC Command Desk',
      signingPublicKeyBase64: json['signingPublicKey'] as String,
      signingPrivateKeyBase64: json['signingPrivateKey'] as String,
      encryptionPublicKeyBase64: json['encryptionPublicKey'] as String,
      encryptionPrivateKeyBase64: json['encryptionPrivateKey'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

/// Loads or generates and persists [DesktopDeviceIdentity] on disk under the
/// desktop application support directory.
class DesktopDeviceIdentityService {
  static const _fileName = 'chiguru_phc_device_identity.json';

  final Directory? overrideDirectory;

  DesktopDeviceIdentityService({this.overrideDirectory});

  Future<DesktopDeviceIdentity> loadOrCreate({
    String phcLabel = 'Thirthahalli PHC Command Desk',
  }) async {
    final file = await _resolveIdentityFile();
    if (file != null && await file.exists()) {
      try {
        final raw = await file.readAsString();
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return DesktopDeviceIdentity.fromJson(decoded);
      } catch (e) {
        debugPrint('Regenerating corrupted DeviceIdentity: $e');
      }
    }

    final identity = await _generate(phcLabel: phcLabel);
    if (file != null) {
      try {
        await file.parent.create(recursive: true);
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(identity.toJson()),
        );
      } catch (e) {
        debugPrint('Unable to persist DeviceIdentity to disk: $e');
      }
    }
    return identity;
  }

  Future<DesktopDeviceIdentity> regenerate({
    String phcLabel = 'Thirthahalli PHC Command Desk',
  }) async {
    final identity = await _generate(phcLabel: phcLabel);
    final file = await _resolveIdentityFile();
    if (file != null) {
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(identity.toJson()),
      );
    }
    return identity;
  }

  Future<DesktopDeviceIdentity> _generate({required String phcLabel}) async {
    final ed25519 = Ed25519();
    final x25519 = X25519();

    final signingPair = await ed25519.newKeyPair();
    final signingPub = await signingPair.extractPublicKey();
    final signingPriv = await signingPair.extractPrivateKeyBytes();

    final encryptionPair = await x25519.newKeyPair();
    final encryptionPub = await encryptionPair.extractPublicKey();
    final encryptionPriv = await encryptionPair.extractPrivateKeyBytes();

    return DesktopDeviceIdentity(
      deviceId: 'phc-gw-${const Uuid().v4().substring(0, 8)}',
      phcLabel: phcLabel,
      signingPublicKeyBase64: base64Encode(signingPub.bytes),
      signingPrivateKeyBase64: base64Encode(signingPriv),
      encryptionPublicKeyBase64: base64Encode(encryptionPub.bytes),
      encryptionPrivateKeyBase64: base64Encode(encryptionPriv),
      createdAt: DateTime.now().toUtc(),
    );
  }

  Future<File?> _resolveIdentityFile() async {
    if (kIsWeb) return null;
    try {
      final dir = overrideDirectory ?? await getApplicationSupportDirectory();
      return File('${dir.path}${Platform.pathSeparator}$_fileName');
    } catch (_) {
      return null;
    }
  }
}
