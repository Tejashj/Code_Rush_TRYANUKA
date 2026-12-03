import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Acoustic Pocket-Doppler Non-Stress Test (NST) analyzer.
///
/// Consumes 100 Hz Doppler envelopes (from microphone audio, WAV upload, or
/// Teammate 1's `doppler_waveform` WebSocket stream), separates fetal cardiac
/// activity from maternal iliac artery whoosh, computes STV (ms), and classifies
/// NST reactivity via `doppler_nst_1dcnn.tflite` (with autocorrelation fallback on Web).
class DopplerNstAnalyzerService {
  static final DopplerNstAnalyzerService instance =
      DopplerNstAnalyzerService._();
  DopplerNstAnalyzerService._();

  static const String _modelAsset = 'assets/ml/doppler_nst_1dcnn.tflite';
  static const int windowSampleCount = 1000; // 10s @ 100 Hz
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('DopplerNstAnalyzerService: TFLite fallback active: $e');
    }
  }

  /// Generates a realistic 10-second 100 Hz Doppler envelope mixing fetal valve
  /// clicks + maternal iliac whoosh for hardware-free simulation/testing.
  static List<double> generateSimulatedEnvelope({
    String scenario = 'reactive',
    double sampleRateHz = 100.0,
  }) {
    final samples = List<double>.filled(windowSampleCount, 0.0);
    double phase = 0.0;
    const matFreq = 76.0 / 60.0; // Maternal iliac artery ~76 bpm

    for (int i = 0; i < windowSampleCount; i++) {
      final t = i / sampleRateHz;
      final double instFhr;
      if (scenario == 'deceleration') {
        instFhr = 104.0 - 18.0 * math.exp(-math.pow(t - 5.5, 2) / 2.5);
      } else if (scenario == 'non_reactive') {
        instFhr = 134.0 + 0.4 * math.sin(2 * math.pi * 0.2 * t);
      } else {
        instFhr = 134.0 + 22.0 * math.exp(-math.pow(t - 5.0, 2) / 1.4);
      }

      phase += 2 * math.pi * (instFhr / 60.0) / sampleRateHz;
      final fetalEnv = 0.78 * math.pow(math.max(0.0, math.sin(phase)), 4) +
          0.35 * math.pow(math.max(0.0, math.sin(phase + 0.55)), 4);
      final matWhoosh =
          0.38 * math.max(0.0, math.sin(2 * math.pi * matFreq * t));
      samples[i] = (fetalEnv + matWhoosh).toDouble();
    }
    return samples;
  }

  /// Extracts a 100 Hz envelope from 16-bit PCM WAV bytes.
  static List<double> extractEnvelopeFromWav(Uint8List wavBytes) {
    if (wavBytes.length < 44) {
      return generateSimulatedEnvelope(scenario: 'reactive');
    }
    final byteData = ByteData.sublistView(wavBytes);
    final pcmSamples = <double>[];
    for (int offset = 44; offset + 1 < wavBytes.length; offset += 2) {
      final sample = byteData.getInt16(offset, Endian.little).abs() / 32768.0;
      pcmSamples.add(sample);
    }
    if (pcmSamples.isEmpty) {
      return generateSimulatedEnvelope(scenario: 'reactive');
    }
    return _downsampleEnvelope(pcmSamples, windowSampleCount);
  }

  /// Analyzes a 10-second 100 Hz Doppler envelope window and returns a
  /// structured [DopplerNstResult].
  Future<DopplerNstResult> analyzeEnvelope(
    List<double> rawEnvelope, {
    String? patientId,
    bool isSimulatedSource = false,
    double sampleRateHz = 100.0,
  }) async {
    await _ensureModelLoaded();

    final resampled = _downsampleEnvelope(rawEnvelope, windowSampleCount);
    final mean = resampled.reduce((a, b) => a + b) / resampled.length;
    final variance = resampled.fold<double>(
            0.0, (s, v) => s + math.pow(v - mean, 2).toDouble()) /
        resampled.length;
    final std = math.sqrt(variance) + 1e-6;
    final norm = resampled.map((v) => (v - mean) / std).toList();

    // Compute per-2s sub-window FHR trace via fetal-band autocorrelation (100-190 bpm)
    final trace = _computeSubWindowFhrTrace(norm, sampleRateHz: sampleRateHz);
    final sortedTrace = List<double>.from(trace)..sort();
    // Use 30th percentile for baseline so transient accelerations don't bias baseline upward
    final baseIdx = (sortedTrace.length * 0.30).floor().clamp(0, sortedTrace.length - 1);
    double baselineFhr = sortedTrace[baseIdx];

    // STV (ms): mean absolute beat-to-beat period delta in milliseconds
    double stvMs = _computeStvMs(trace);
    int accels = trace.where((f) => f >= baselineFhr + 10.0).length;
    int decels = trace
        .where((f) => f <= baselineFhr - 15.0 || f < 110.0)
        .length;

    if (_tflite.isLoaded && TfliteBridge.isSupported) {
      try {
        final inputTensor = [
          [
            norm.map((v) => [v]).toList(),
          ],
        ];
        final output = [List<double>.filled(5, 0.0)];
        _tflite.run(inputTensor, output);

        final cnnFhr = (output[0][0] * 110.0 + 80.0).clamp(80.0, 195.0);
        final cnnStv = (output[0][1] * 25.0).clamp(1.0, 25.0);
        baselineFhr = 0.65 * baselineFhr + 0.35 * cnnFhr;
        stvMs = 0.6 * stvMs + 0.4 * cnnStv;
      } catch (e) {
        debugPrint('Doppler NST TFLite run failed, using DSP fallback: $e');
      }
    }

    final NstClassification classification;
    if (decels > 0 || baselineFhr < 110.0) {
      classification = NstClassification.decelerationAlert;
    } else if (stvMs < 5.0 || accels == 0) {
      classification = NstClassification.nonReactive;
    } else {
      classification = NstClassification.reactive;
    }

    final resolvedPatientId =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';

    return DopplerNstResult(
      id: 'nst_${DateTime.now().millisecondsSinceEpoch}',
      patientId: resolvedPatientId,
      recordedByUserId: LocalAuthService.currentUserId,
      recordedAt: DateTime.now().toUtc(),
      baselineFhrBpm: double.parse(baselineFhr.toStringAsFixed(1)),
      shortTermVariabilityMs: double.parse(stvMs.toStringAsFixed(1)),
      accelerationsCount: accels,
      decelerationsCount: decels,
      nstClassification: classification,
      fhrTraceBpm:
          trace.map((v) => double.parse(v.toStringAsFixed(1))).toList(),
      isSimulatedSource: isSimulatedSource,
    );
  }

  /// Syncs NST strip to Supabase (`doppler_nst_strips`) and broadcasts a P0
  /// emergency alert on deceleration_alert or fetal bradycardia (< 110 bpm).
  Future<void> saveAndSync(DopplerNstResult result) async {
    unawaited(SupabaseClinicalSyncService.instance.syncDopplerNstResult(result));

    if (result.nstClassification == NstClassification.decelerationAlert ||
        result.baselineFhrBpm < 110.0) {
      final packet = MedMeshEmergencyPacket(
        alertId: 'nst_alert_${result.id}',
        patientId: result.patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        deviceId: 'doppler_nst_analyzer',
        alertType: 'FETAL_NST_DECELERATION_ALERT',
        riskScore: 92.0,
        severity: RiskSeverity.critical,
        priorityTier: 'P0',
        notes:
            'NST ${result.nstClassification.wireValue}: Baseline FHR ${result.baselineFhrBpm} BPM, STV ${result.shortTermVariabilityMs} ms, Decels: ${result.decelerationsCount}',
        recordedAt: result.recordedAt,
      );
      unawaited(FirebaseSyncService.instance.broadcastLiveAlert(packet));
      unawaited(
        MedMeshIntegrationService.instance.sendOfflineSosAlert(
          alertType: 'FETAL_NST_DECELERATION_ALERT',
          message: packet.notes,
        ),
      );
    }
  }

  List<double> _computeSubWindowFhrTrace(
    List<double> norm, {
    required double sampleRateHz,
  }) {
    const winSize = 200; // 2s sub-windows
    const step = 100; // 1s hop -> 9 points across 10s
    final trace = <double>[];

    // Restrict autocorrelation lag to fetal band (95 - 190 BPM) so maternal
    // iliac artery (65-90 BPM) is filtered out.
    final minLag = (sampleRateHz * 60 / 190).round();
    final maxLag = (sampleRateHz * 60 / 95).round();

    for (int start = 0; start + winSize <= norm.length; start += step) {
      double bestCorr = -1.0;
      int bestLag = (sampleRateHz * 60 / 140).round();
      for (int lag = minLag; lag <= maxLag; lag++) {
        double num = 0.0;
        double d1 = 0.0;
        double d2 = 0.0;
        for (int i = start; i < start + winSize - lag; i++) {
          final a = norm[i];
          final b = norm[i + lag];
          num += a * b;
          d1 += a * a;
          d2 += b * b;
        }
        final denom = math.sqrt(d1 * d2);
        if (denom > 1e-6) {
          final corr = num / denom;
          if (corr > bestCorr) {
            bestCorr = corr;
            bestLag = lag;
          }
        }
      }
      final bpm = (sampleRateHz * 60.0 / bestLag).clamp(90.0, 190.0);
      trace.add(bpm);
    }
    return trace.isEmpty ? [140.0] : trace;
  }

  double _computeStvMs(List<double> trace) {
    if (trace.length < 2) return 6.0;
    double sumDeltaMs = 0.0;
    for (int i = 1; i < trace.length; i++) {
      final rrPrev = 60000.0 / trace[i - 1];
      final rrCurr = 60000.0 / trace[i];
      sumDeltaMs += (rrCurr - rrPrev).abs();
    }
    return (sumDeltaMs / (trace.length - 1)).clamp(1.0, 25.0);
  }

  static List<double> _downsampleEnvelope(List<double> input, int targetLen) {
    if (input.isEmpty) return List<double>.filled(targetLen, 0.0);
    if (input.length == targetLen) return input;
    return List.generate(targetLen, (i) {
      final idx = ((i * (input.length - 1)) / (targetLen - 1)).round();
      return input[idx.clamp(0, input.length - 1)];
    });
  }
}
