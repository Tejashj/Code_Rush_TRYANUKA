import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
new_content = '''import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

class NfcMeshService {
  static final NfcMeshService _instance = NfcMeshService._internal();
  static NfcMeshService get instance => _instance;

  NfcMeshService._internal();

  bool _isAvailable = false;

  Future<void> initialize() async {
    final availability = await NfcManager.instance.checkAvailability();
    _isAvailable = availability == NfcAvailability.enabled;
    if (!_isAvailable) {
      debugPrint('NFC is not available on this device.');
    } else {
      debugPrint('NFC Manager initialized successfully.');
    }
  }

  bool get isAvailable => _isAvailable;

  /// Starts an NFC session to write/beam the payload to another device.
  Future<void> startNfcBeam(String payload, BuildContext context) async {
    if (!_isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NFC is not available on this device.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('NFC Ready. Hold devices back-to-back...'),
        backgroundColor: Colors.blueAccent,
        duration: Duration(seconds: 4),
      ),
    );

    try {
      await NfcManager.instance.startSession(
        pollingOptions: {NfcPollingOption.iso14443},
        onDiscovered: (NfcTag tag) async {
          final ndef = Ndef.from(tag);
          if (ndef == null || !ndef.isWritable) {
            await NfcManager.instance.stopSession();
            return;
          }
          final record = NdefRecord(
            typeNameFormat: NdefTypeNameFormat.nfcWellknown,
            type: Uint8List.fromList([0x54]), // 'T' (Text)
            identifier: Uint8List.fromList([]),
            payload: Uint8List.fromList([0x02, 0x65, 0x6e] + utf8.encode(payload)), // 'en' + text
          );
          final message = NdefMessage([record]);
          await ndef.write(message);
          await NfcManager.instance.stopSession();
        }
      );
    } catch (e) {
      debugPrint('Error starting NFC session: ');
    }
  }

  /// Starts listening for incoming MedMesh NFC payloads.
  Future<void> startNfcListening(Function(String) onPayloadReceived) async {
    if (!_isAvailable) return;
    try {
      await NfcManager.instance.startSession(
        pollingOptions: {NfcPollingOption.iso14443},
        onDiscovered: (NfcTag tag) async {
          final ndef = Ndef.from(tag);
          if (ndef == null) {
            await NfcManager.instance.stopSession();
            return;
          }
          final cachedMessage = ndef.cachedMessage;
          if (cachedMessage != null && cachedMessage.records.isNotEmpty) {
            final record = cachedMessage.records.first;
            if (record.typeNameFormat == NdefTypeNameFormat.nfcWellknown) {
              final languageCodeLength = record.payload[0] & 0x1F;
              final textData = record.payload.sublist(1 + languageCodeLength);
              final payload = utf8.decode(textData);
              onPayloadReceived(payload);
            }
          }
          await NfcManager.instance.stopSession();
        }
      );
    } catch (e) {
      debugPrint('Error starting NFC listener: ');
    }
  }

  Future<void> stopNfcSession() async {
    if (_isAvailable) {
      await NfcManager.instance.stopSession();
    }
  }
}
'''
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(new_content)
print('Updated nfc_mesh_service for 4.2.1')
