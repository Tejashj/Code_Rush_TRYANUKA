import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Parsed telemetry payload from the ESP32 Dev Module (`GET http://192.168.4.1/data`).
///
/// Strictly separates raw hardware values from clinical validity flags so UI
/// never displays fabricated or stale BPM readings when [bpmValid] is false
/// or [leadOff] is true.
class SensorDataModel extends Equatable {
  const SensorDataModel({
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
  final DateTime receivedAt;

  /// Only valid when [bpmValid] is true, [leadOff] is false, and [bpm] > 0.
  bool get isBpmDisplayValid => bpmValid && !leadOff && bpm > 0;

  /// Returns formatted BPM string or `'--'` when invalid / electrodes off.
  String get displayBpmText => isBpmDisplayValid ? '$bpm' : '--';

  /// Safely parses a JSON response body from the ESP32 `/data` endpoint.
  /// Returns `null` on malformed JSON or non-object payloads.
  static SensorDataModel? tryParseJson(
    String rawBody, {
    DateTime? receivedAt,
  }) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) return null;
      return SensorDataModel.fromJson(decoded, receivedAt: receivedAt);
    } catch (_) {
      return null;
    }
  }

  factory SensorDataModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? receivedAt,
  }) {
    final rawFsrLevel = _toInt(json['fsr_level']);
    return SensorDataModel(
      uptimeMs: _toInt(json['uptime_ms']),
      bpm: _toInt(json['bpm']),
      bpmValid: _toBool(json['bpm_valid']),
      leadOff: _toBool(json['lead_off']),
      loPlus: _toInt(json['lo_plus']),
      loMinus: _toInt(json['lo_minus']),
      ecgRaw: _toInt(json['ecg_raw']),
      ecgSignal: _toInt(json['ecg_signal']),
      fsrRaw: _toInt(json['fsr_raw']),
      fsrBaseline: _toInt(json['fsr_baseline']),
      fsrLevel: rawFsrLevel.clamp(0, 100),
      fsrPressed: _toBool(json['fsr_pressed']),
      receivedAt: receivedAt ?? DateTime.now().toUtc(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      return lower == 'true' || lower == '1';
    }
    return false;
  }

  @override
  List<Object?> get props => [
        uptimeMs,
        bpm,
        bpmValid,
        leadOff,
        loPlus,
        loMinus,
        ecgRaw,
        ecgSignal,
        fsrRaw,
        fsrBaseline,
        fsrLevel,
        fsrPressed,
        receivedAt,
      ];
}
