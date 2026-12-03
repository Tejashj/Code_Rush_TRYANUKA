import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/doppler_nst/services/doppler_nst_analyzer_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Parsed JSON telemetry frame from Teammate 1's ESP32 edge node.
class Esp32PulseFrame {
  final String patientId;
  final String deviceId;
  final double bpm;
  final double rrIntervalMs;
  final double signalQuality;
  final List<double> pulseWaveform;
  final List<double> dopplerWaveform;
  final bool isSimulatedDoppler;
  final DateTime receivedAt;

  const Esp32PulseFrame({
    required this.patientId,
    required this.deviceId,
    required this.bpm,
    required this.rrIntervalMs,
    required this.signalQuality,
    required this.pulseWaveform,
    required this.dopplerWaveform,
    required this.isSimulatedDoppler,
    required this.receivedAt,
  });

  factory Esp32PulseFrame.fromJson(Map<String, dynamic> json) {
    List<double> toDoubleList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => (e as num).toDouble()).toList();
    }

    return Esp32PulseFrame(
      patientId: (json['patient_id'] ?? 'local_patient').toString(),
      deviceId: (json['device_id'] ?? 'esp32_pulse_node').toString(),
      bpm: ((json['bpm'] ?? 0) as num).toDouble(),
      rrIntervalMs: ((json['rr_interval_ms'] ?? 750) as num).toDouble(),
      signalQuality: ((json['signal_quality'] ?? 0.9) as num).toDouble(),
      pulseWaveform: toDoubleList(json['pulse_waveform']),
      dopplerWaveform: toDoubleList(json['doppler_waveform']),
      isSimulatedDoppler: json['is_simulated_doppler'] == true,
      receivedAt: DateTime.now().toUtc(),
    );
  }
}

/// Live hardware bridge connecting to Teammate 1's ESP32 WebSocket
/// (`ws://192.168.4.1:81/pulse`) and Supabase `hr_anomaly_alerts`, with a
/// built-in Realistic Hardware Emulator toggle for hardware-free demos.
class Teammate1Esp32Bridge {
  static final Teammate1Esp32Bridge instance = Teammate1Esp32Bridge._();
  Teammate1Esp32Bridge._();

  static const String defaultWsUrl = 'ws://192.168.4.1:81/pulse';

  WebSocketChannel? _wsChannel;
  StreamSubscription? _wsSub;
  Timer? _emulatorTimer;
  Timer? _hrPollTimer;

  bool _isConnected = false;
  bool _emulatorActive = false;
  DateTime? _lastTwinEval;

  final ValueNotifier<bool> connectedNotifier = ValueNotifier(false);
  final ValueNotifier<bool> emulatorNotifier = ValueNotifier(false);
  final ValueNotifier<Esp32PulseFrame?> latestFrameNotifier =
      ValueNotifier(null);
  final ValueNotifier<DopplerNstResult?> latestNstNotifier =
      ValueNotifier(null);
  final ValueNotifier<int> offlinePendingCountNotifier = ValueNotifier(0);

  final List<Future<void> Function()> _pendingSyncActions = [];
  final List<double> _dopplerBuffer = [];

  bool get isConnected => _isConnected;
  bool get isEmulatorActive => _emulatorActive;

  void enqueueOfflineTask(Future<void> Function() task) {
    _pendingSyncActions.add(task);
    offlinePendingCountNotifier.value = _pendingSyncActions.length;
  }

  Future<int> flushOfflineQueueNow() async {
    final actions = List<Future<void> Function()>.from(_pendingSyncActions);
    _pendingSyncActions.clear();
    offlinePendingCountNotifier.value = 0;

    int flushed = 0;
    for (final act in actions) {
      try {
        await act();
        flushed++;
      } catch (_) {
        _pendingSyncActions.add(act);
      }
    }
    offlinePendingCountNotifier.value = _pendingSyncActions.length;
    return flushed;
  }

  /// Connects to Teammate 1's ESP32 WebSocket and starts polling `hr_anomaly_alerts`.
  Future<void> connectLive({String wsUrl = defaultWsUrl}) async {
    stopEmulator();
    await disconnect();
    try {
      _wsChannel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _isConnected = true;
      connectedNotifier.value = true;

      _wsSub = _wsChannel!.stream.listen(
        (raw) async {
          try {
            final decoded = jsonDecode(raw.toString());
            if (decoded is Map) {
              await parseAndRouteFrame(Map<String, dynamic>.from(decoded));
            }
          } catch (e) {
            debugPrint('Teammate1Esp32Bridge frame parse warning: $e');
          }
        },
        onError: (_) {
          _isConnected = false;
          connectedNotifier.value = false;
        },
        onDone: () {
          _isConnected = false;
          connectedNotifier.value = false;
        },
      );
    } catch (e) {
      debugPrint('Teammate1Esp32Bridge connect skipped: $e');
      _isConnected = false;
      connectedNotifier.value = false;
    }

    _startHrAnomalyPolling();
  }

  Future<void> disconnect() async {
    _hrPollTimer?.cancel();
    await _wsSub?.cancel();
    await _wsChannel?.sink.close();
    _wsSub = null;
    _wsChannel = null;
    _isConnected = false;
    connectedNotifier.value = false;
  }

  /// Starts the Realistic Hardware Emulator emitting Teammate 1 JSON frames
  /// every 2 seconds so live demos work without physical ESP32 hardware.
  void startEmulator({String dopplerScenario = 'reactive'}) {
    _emulatorTimer?.cancel();
    _emulatorActive = true;
    emulatorNotifier.value = true;
    connectedNotifier.value = true;

    int tick = 0;
    _emitSimulatedFrame(tick++, dopplerScenario);
    _emulatorTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _emitSimulatedFrame(tick++, dopplerScenario);
    });
  }

  void stopEmulator() {
    _emulatorTimer?.cancel();
    _emulatorTimer = null;
    _emulatorActive = false;
    emulatorNotifier.value = false;
    if (!_isConnected) {
      connectedNotifier.value = false;
    }
  }

  Future<void> _emitSimulatedFrame(int tick, String dopplerScenario) async {
    final pid = LocalAuthService.effectivePatientId ?? 'local_patient';
    final bpm = 78.0 + 6.0 * math.sin(tick * 0.4);
    final pulseWave = List.generate(
      40,
      (i) => math.sin(2 * math.pi * (bpm / 60.0) * (i / 40.0)),
    );
    final dopplerEnv = DopplerNstAnalyzerService.generateSimulatedEnvelope(
      scenario: dopplerScenario,
    );

    await parseAndRouteFrame({
      'patient_id': pid,
      'device_id': 'esp32_emulator_node',
      'bpm': double.parse(bpm.toStringAsFixed(1)),
      'rr_interval_ms': double.parse((60000.0 / bpm).toStringAsFixed(0)),
      'signal_quality': 0.94,
      'pulse_waveform': pulseWave,
      'doppler_waveform': dopplerEnv,
      'is_simulated_doppler': true,
    });
  }

  /// Parses an incoming Teammate 1 JSON frame and routes `bpm` to
  /// [PersonalBaselineEngine] + [DigitalTwinService] and `doppler_waveform`
  /// to [DopplerNstAnalyzerService].
  Future<Esp32PulseFrame> parseAndRouteFrame(Map<String, dynamic> json) async {
    final frame = Esp32PulseFrame.fromJson(json);
    latestFrameNotifier.value = frame;

    final resolvedPid = frame.patientId.isNotEmpty
        ? frame.patientId
        : (LocalAuthService.effectivePatientId ?? 'local_patient');

    if (frame.bpm > 0) {
      final hrScore = frame.bpm >= 115
          ? 0.78
          : frame.bpm >= 100
              ? 0.45
              : 0.14;
      final reading = VitalsReading(
        id: 'esp32_${frame.receivedAt.millisecondsSinceEpoch}',
        patientId: resolvedPid,
        recordedByUserId: LocalAuthService.currentUserId,
        gestationalWeek: 30.0,
        systolicBp: 118.0,
        diastolicBp: 76.0,
        heartRate: frame.bpm,
        spO2: 98.0,
        temperature: 36.8,
        respiratoryRate: 16.0,
        bloodGlucose: 92.0,
        hemoglobin: 11.4,
        bodyWeight: 62.0,
        fetalHeartRate: 140.0,
        urineProtein: 0.0,
        riskScore: hrScore * 100.0,
        isAnomaly: frame.bpm >= 115,
        severity: RiskSeverity.fromScore(hrScore * 100.0),
        source: 'esp32_ws',
        recordedAt: frame.receivedAt,
      );

      await PersonalBaselineEngine.instance.cacheReading(reading);
      enqueueOfflineTask(
        () => SupabaseClinicalSyncService.instance.syncVitalsReading(reading),
      );

      final now = DateTime.now();
      if (_lastTwinEval == null ||
          now.difference(_lastTwinEval!) >= const Duration(seconds: 10)) {
        _lastTwinEval = now;
        unawaited(
          DigitalTwinService.instance.evaluatePatient(
            patientId: resolvedPid,
            hrAnomalyScore: hrScore,
            syncToCloud: false,
          ),
        );
      }
    }

    if (frame.dopplerWaveform.isNotEmpty) {
      _dopplerBuffer.addAll(frame.dopplerWaveform);
      if (_dopplerBuffer.length >= 200) {
        final window = List<double>.from(_dopplerBuffer);
        _dopplerBuffer.clear();
        final nst = await DopplerNstAnalyzerService.instance.analyzeEnvelope(
          window,
          patientId: resolvedPid,
          isSimulatedSource: frame.isSimulatedDoppler,
        );
        latestNstNotifier.value = nst;
        enqueueOfflineTask(
          () => DopplerNstAnalyzerService.instance.saveAndSync(nst),
        );
      }
    }

    return frame;
  }

  void _startHrAnomalyPolling() {
    _hrPollTimer?.cancel();
    _hrPollTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      final client = SupabaseService.clientOrNull;
      final pid = LocalAuthService.effectivePatientId;
      if (client == null || pid == null) return;
      try {
        final rows = await client
            .from('hr_anomaly_alerts')
            .select()
            .eq('patient_id', pid)
            .order('created_at', ascending: false)
            .limit(1);
        if (rows.isNotEmpty) {
          final row = Map<String, dynamic>.from(rows.first);
          final score =
              ((row['anomaly_score'] ?? row['risk_score'] ?? 0.5) as num)
                  .toDouble();
          await DigitalTwinService.instance.evaluatePatient(
            patientId: pid,
            hrAnomalyScore: score > 1.0 ? score / 100.0 : score,
            syncToCloud: false,
          );
        }
      } catch (_) {}
    });
  }
}
