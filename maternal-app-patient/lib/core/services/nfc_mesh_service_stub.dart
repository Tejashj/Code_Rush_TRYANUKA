import 'package:flutter/material.dart';

class NfcMeshService {
  static final NfcMeshService _instance = NfcMeshService._internal();
  static NfcMeshService get instance => _instance;

  NfcMeshService._internal();

  bool get isAvailable => false;

  Future<void> initialize() async {}

  Future<void> startNfcBeam(String payload, BuildContext context) async {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('NFC is not supported on Web.')),
    );
  }

  Future<void> startNfcListening(Function(String) onPayloadReceived) async {}

  Future<void> stopNfcSession() async {}
}
