import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
new_content = '''import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

class NfcMeshService {
  static final NfcMeshService _instance = NfcMeshService._internal();
  static NfcMeshService get instance => _instance;

  NfcMeshService._internal();

  bool _isAvailable = false;

  Future<void> initialize() async {
    _isAvailable = await NfcManager.instance.isAvailable();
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
        onDiscovered: (NfcTag tag) async {
          // Write logic
          final ndef = Ndef.from(tag);
          if (ndef == null || !ndef.isWritable) {
            await NfcManager.instance.stopSession(errorMessage: 'Tag not writable');
            return;
          }
          final record = NdefRecord.createText(payload);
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
        onDiscovered: (NfcTag tag) async {
          final ndef = Ndef.from(tag);
          if (ndef == null) return;
          final cachedMessage = ndef.cachedMessage;
          if (cachedMessage != null && cachedMessage.records.isNotEmpty) {
            final record = cachedMessage.records.first;
            if (record.typeNameFormat == NdefTypeNameFormat.nfcWellknown) {
              final languageCodeLength = record.payload[0];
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
print('Updated nfc_mesh_service')
