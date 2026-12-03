import 'dart:io';
import 'package:chiguru_doctor_desktop/core/services/desktop_device_identity_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DesktopDeviceIdentityService persists and reloads Ed25519/X25519 keys', () async {
    final tempDir = await Directory.systemTemp.createTemp('chiguru_identity_test_');
    addTearDown(() => tempDir.delete(recursive: true));

    final service = DesktopDeviceIdentityService(overrideDirectory: tempDir);
    final created = await service.loadOrCreate(phcLabel: 'Thirthahalli Test Desk');
    final reloaded = await service.loadOrCreate(phcLabel: 'Thirthahalli Test Desk');

    expect(created.deviceId, startsWith('phc-gw-'));
    expect(reloaded.deviceId, created.deviceId);
    expect(reloaded.signingPublicKeyBase64, created.signingPublicKeyBase64);
    expect(reloaded.encryptionPublicKeyBase64, created.encryptionPublicKeyBase64);

    final rotated = await service.regenerate(phcLabel: 'Thirthahalli Test Desk');
    expect(rotated.deviceId, isNot(created.deviceId));
  });
}
