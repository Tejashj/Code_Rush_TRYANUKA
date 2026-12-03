import 'dart:async';
import 'dart:math';
import 'package:chiguru_app_interface/features/aura/models/biometric_data.dart';
import 'secure_database_service.dart';

class BleWearableService {
  final SecureDatabaseService _db;
  final StreamController<BiometricData> _biometricStreamController =
      StreamController<BiometricData>.broadcast();
  Timer? _mockTimer;

  BleWearableService(this._db);

  Stream<BiometricData> get biometricStream => _biometricStreamController.stream;

  Future<void> startBleScan() async {
    if (_mockTimer != null) return;
    final random = Random();
    _mockTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final bioData = BiometricData()
        ..timestamp = DateTime.now()
        ..heartRate = 65 + random.nextInt(15)
        ..spo2 = 96 + random.nextInt(4)
        ..hrv = 48.0 + random.nextDouble() * 20.0;
      _biometricStreamController.add(bioData);
      await _db.saveBiometricData(bioData);
    });
  }

  void dispose() {
    _mockTimer?.cancel();
    _biometricStreamController.close();
  }
}
