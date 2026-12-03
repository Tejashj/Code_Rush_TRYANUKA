import 'package:isar/isar.dart';

part 'biometric_data.g.dart';

@collection
class BiometricData {
  Id id = Isar.autoIncrement;

  late DateTime timestamp;

  late int heartRate;

  late int spo2;

  late double hrv; // Heart Rate Variability
}
