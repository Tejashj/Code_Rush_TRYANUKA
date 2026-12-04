/// Immutable snapshot of one raw JSON packet from `GET http://192.168.4.1/data`.
class Esp32SensorReading {
  const Esp32SensorReading({
    required this.uptimeMs,
    required this.bpm,
    required this.bpmValid,
    required this.leadOff,
    required this.loPlus,
    required this.loMinus,
    required this.ecgRaw,
    required this.ecgSignal,
    required this.fsrRaw,
    required this.fsrBaseline,
    required this.fsrLevel,
    required this.fsrPressed,
    this.ppgSignal = 0,
    this.ppgValid = false,
    required this.receivedAt,
  });

  final int uptimeMs;
  final int bpm;
  final bool bpmValid;
  final bool leadOff;
  final int loPlus;
  final int loMinus;
  final int ecgRaw;
  final int ecgSignal;
  final int fsrRaw;
  final int fsrBaseline;
  final int fsrLevel;
  final bool fsrPressed;
  final int ppgSignal;
  final bool ppgValid;
  final DateTime receivedAt;

  /// Delta above calibrated FSR baseline (clamped to >= 0).
  int get fsrDelta => (fsrRaw - fsrBaseline).clamp(0, 4095);

  factory Esp32SensorReading.fromJson(
    Map<String, dynamic> json, {
    DateTime? receivedAt,
  }) {
    int toInt(dynamic v, [int fallback = 0]) {
      if (v is int) return v;
      if (v is num) return v.round();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    bool toBool(dynamic v, [bool fallback = false]) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final lower = v.toLowerCase().trim();
        if (lower == 'true' || lower == '1') return true;
        if (lower == 'false' || lower == '0') return false;
      }
      return fallback;
    }

    return Esp32SensorReading(
      uptimeMs: toInt(json['uptime_ms']),
      bpm: toInt(json['bpm']),
      bpmValid: toBool(json['bpm_valid']),
      leadOff: toBool(json['lead_off']),
      loPlus: toInt(json['lo_plus']),
      loMinus: toInt(json['lo_minus']),
      ecgRaw: toInt(json['ecg_raw']),
      ecgSignal: toInt(json['ecg_signal']),
      fsrRaw: toInt(json['fsr_raw']),
      fsrBaseline: toInt(json['fsr_baseline']),
      fsrLevel: toInt(json['fsr_level']).clamp(0, 100),
      fsrPressed: toBool(json['fsr_pressed']),
      ppgSignal: toInt(json['ppg_signal'] ?? json['ppg_raw']),
      ppgValid: toBool(json['ppg_valid']),
      receivedAt: receivedAt ?? DateTime.now(),
    );
  }
}
