import 'dart:async';
import 'dart:math';
import 'package:chiguru_app_interface/features/aura/models/biometric_data.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'secure_database_service.dart';

class BleWearableService {
  final SecureDatabaseService _db;
  final StreamController<BiometricData> _biometricStreamController =
      StreamController<BiometricData>.broadcast();
  StreamSubscription? _scanSubscription;
  BluetoothDevice? _connectedDevice;
  Timer? _mockTimer;
  bool _isMockActive = false;

  BleWearableService(this._db);

  Stream<BiometricData> get biometricStream => _biometricStreamController.stream;

  Future<void> startBleScan() async {
    if (await FlutterBluePlus.isSupported == false) {
      _startMockWearableStream();
      return;
    }

    _scanSubscription = FlutterBluePlus.onScanResults.listen((results) async {
      for (final ScanResult r in results) {
        if (r.device.platformName.contains('AuraWear') ||
            r.device.platformName.contains('HeartRate')) {
          await _scanSubscription?.cancel();
          await FlutterBluePlus.stopScan();
          await _connectToDevice(r.device);
          break;
        }
      }
    });

    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      Future.delayed(const Duration(seconds: 10), () {
        if (_connectedDevice == null && !_isMockActive) {
          _startMockWearableStream();
        }
      });
    } catch (_) {
      _startMockWearableStream();
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      _connectedDevice = device;
      _stopMockWearableStream();

      final services = await device.discoverServices();
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (characteristic.properties.notify) {
            await characteristic.setNotifyValue(true);
            characteristic.onValueReceived.listen((value) async {
              final bioData = _parseBlePayload(value);
              _biometricStreamController.add(bioData);
              await _db.saveBiometricData(bioData);
            });
          }
        }
      }
    } catch (_) {
      _startMockWearableStream();
    }
  }

  BiometricData _parseBlePayload(List<int> value) {
    int hr = 70;
    int spo2 = 98;
    double hrv = 55.0;

    if (value.isNotEmpty) hr = value[0];
    if (value.length > 1) spo2 = value[1];
    if (value.length > 2) hrv = value[2].toDouble();

    return BiometricData()
      ..timestamp = DateTime.now()
      ..heartRate = hr
      ..spo2 = spo2
      ..hrv = hrv;
  }

  void _startMockWearableStream() {
    if (_isMockActive) return;
    _isMockActive = true;
    final random = Random();

    _mockTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final bioData = BiometricData()
        ..timestamp = DateTime.now()
        ..heartRate = 60 + random.nextInt(20)
        ..spo2 = 95 + random.nextInt(5)
        ..hrv = 45.0 + random.nextDouble() * 25.0;

      _biometricStreamController.add(bioData);
      await _db.saveBiometricData(bioData);
    });
  }

  void _stopMockWearableStream() {
    _mockTimer?.cancel();
    _isMockActive = false;
  }

  void dispose() {
    _scanSubscription?.cancel();
    _connectedDevice?.disconnect();
    _stopMockWearableStream();
    _biometricStreamController.close();
  }
}
