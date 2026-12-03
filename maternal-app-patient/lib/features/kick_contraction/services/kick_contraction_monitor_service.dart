import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/bridge/biometric_stream_manager.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

enum AbdominalMotionClass {
  maternalMotion,
  fetalKick,
  uterineContraction,
}

/// Automated 3-axis abdominal accelerometer fetal kick & contraction classifier.
///
/// Runs `assets/ml/kick_contraction_tcn.tflite` via [TfliteBridge] on mobile
/// and falls back to impulse-peak + slow-wave envelope heuristics on Web.
class KickContractionMonitorService {
  static final KickContractionMonitorService instance =
      KickContractionMonitorService._();
  KickContractionMonitorService._();

  static const String _modelAsset = 'assets/ml/kick_contraction_tcn.tflite';
  static const int windowSamples = 300; // 15s @ 20 Hz
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('KickContractionMonitorService: TFLite fallback active: $e');
    }
  }

  /// Generates a 15s @ 20 Hz `[x, y, z]` window for simulation/testing.
  static List<List<double>> generateSimulatedWindow({
    required AbdominalMotionClass eventType,
  }) {
    const sampleRate = 20.0;
    return List.generate(windowSamples, (i) {
      final t = i / sampleRate;
      final resp = 0.06 * math.sin(2 * math.pi * 0.25 * t);
      double x = resp;
      double y = 0.5 * resp;
      double z = 0.8 * resp;

      if (eventType == AbdominalMotionClass.maternalMotion) {
        x += 0.35 * math.sin(2 * math.pi * 1.7 * t);
        y += 0.42 * math.cos(2 * math.pi * 1.7 * t);
        z += 0.25 * math.sin(2 * math.pi * 1.7 * t + 0.5);
      } else if (eventType == AbdominalMotionClass.fetalKick) {
        final impulse = 0.92 * math.exp(-math.pow(t - 7.5, 2) / 0.08);
        z += impulse;
        x += 0.45 * impulse;
      } else {
        final wave = 0.52 * math.exp(-math.pow(t - 7.5, 2) / 14.0);
        z += wave;
        y += 0.35 * wave;
      }
      return [x, y, z];
    });
  }

  /// Classifies a 15-second 3-axis `[x, y, z]` abdominal motion window.
  Future<AbdominalMotionClass> classifyWindow(
    List<List<double>> xyzWindow,
  ) async {
    await _ensureModelLoaded();
    final norm = _resampleAndRemoveBaseline(xyzWindow);

    if (_tflite.isLoaded && TfliteBridge.isSupported) {
      try {
        final inputTensor = [
          [norm],
        ];
        final output = [List<double>.filled(3, 0.0)];
        _tflite.run(inputTensor, output);
        final logits = output[0];
        int bestIdx = 0;
        for (int i = 1; i < 3; i++) {
          if (logits[i] > logits[bestIdx]) bestIdx = i;
        }
        return AbdominalMotionClass.values[bestIdx];
      } catch (e) {
        debugPrint('Kick/Contraction TFLite run failed, using heuristic: $e');
      }
    }

    // Web / deterministic DSP fallback:
    // - fetal_kick: high peak-to-mean crest factor on Z axis (<1.5s impulse)
    // - maternal_motion: sustained rhythmic power on X/Y > 1 Hz
    // - uterine_contraction: slow bell-shaped positive shift on Z
    final zVals = norm.map((e) => e[2]).toList();
    final xVals = norm.map((e) => e[0]).toList();
    final zMax = zVals.map((v) => v.abs()).reduce(math.max);
    final zMeanAbs =
        zVals.map((v) => v.abs()).reduce((a, b) => a + b) / zVals.length;
    final crestFactor = zMeanAbs > 1e-4 ? zMax / zMeanAbs : 0.0;

    final xZeroCrossings = _zeroCrossings(xVals);
    if (crestFactor >= 4.2 && zMax >= 0.45) {
      return AbdominalMotionClass.fetalKick;
    }
    if (xZeroCrossings >= 24) {
      return AbdominalMotionClass.maternalMotion;
    }
    if (zMeanAbs >= 0.14) {
      return AbdominalMotionClass.uterineContraction;
    }
    return AbdominalMotionClass.maternalMotion;
  }

  /// Evaluates labor stage & reduced fetal movement alert from session stats.
  FetalKickContractionLog buildSessionLog({
    required String patientId,
    required DateTime sessionStart,
    required double durationMinutes,
    required int fetalKickCount,
    required List<DateTime> contractionTimestamps,
    double avgContractionDurationSec = 45.0,
  }) {
    double avgIntervalSec = 0.0;
    if (contractionTimestamps.length >= 2) {
      double sumSec = 0.0;
      for (int i = 1; i < contractionTimestamps.length; i++) {
        sumSec += contractionTimestamps[i]
            .difference(contractionTimestamps[i - 1])
            .inSeconds
            .abs();
      }
      avgIntervalSec = sumSec / (contractionTimestamps.length - 1);
    }

    final LaborStageInference stage;
    if (contractionTimestamps.length >= 3 &&
        avgIntervalSec > 0 &&
        avgIntervalSec <= 300.0) {
      stage = LaborStageInference.activeLabor;
    } else if (contractionTimestamps.length >= 2 && avgIntervalSec <= 600.0) {
      stage = LaborStageInference.prodromal;
    } else if (contractionTimestamps.isNotEmpty) {
      stage = LaborStageInference.braxtonHicks;
    } else {
      stage = LaborStageInference.quiescent;
    }

    final bool reducedMovement =
        durationMinutes >= 120.0 && fetalKickCount < 10;

    return FetalKickContractionLog(
      id: 'kc_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      recordedByUserId: LocalAuthService.currentUserId,
      sessionStart: sessionStart.toUtc(),
      durationMinutes: double.parse(durationMinutes.toStringAsFixed(1)),
      fetalKickCount: fetalKickCount,
      contractionCount: contractionTimestamps.length,
      avgContractionIntervalSec:
          double.parse(avgIntervalSec.toStringAsFixed(1)),
      avgContractionDurationSec:
          double.parse(avgContractionDurationSec.toStringAsFixed(1)),
      laborStageInference: stage,
      reducedMovementAlert: reducedMovement,
    );
  }

  /// Persists session log to Supabase (`kick_contraction_logs`) + `subjective_vitals`
  /// local Isar DB, and triggers live alert on active labor or reduced movement.
  Future<void> saveAndSync(FetalKickContractionLog log) async {
    final stream = BiometricStreamManager();
    await stream.submitKinesthetic(
      kickCount: log.fetalKickCount,
      hiccupRhythm: false,
      quality: MovementQuality.sharpJabs,
      lightening: log.laborStageInference == LaborStageInference.activeLabor,
    );
    await stream.submitPainProfile(
      category: log.contractionCount > 0
          ? PainCategory.bandLikeSqueezing
          : PainCategory.none,
      durationMs: (log.avgContractionDurationSec * 1000).round(),
      frequencyMs: (log.avgContractionIntervalSec * 1000).round(),
    );

    unawaited(SupabaseClinicalSyncService.instance.syncKickContractionLog(log));

    if (log.reducedMovementAlert ||
        log.laborStageInference == LaborStageInference.activeLabor) {
      unawaited(
        FirebaseSyncService.instance.broadcastLiveAlert(
          MedMeshEmergencyPacket(
            alertId: 'kc_alert_${log.id}',
            patientId: log.patientId,
            recordedByUserId: LocalAuthService.currentUserId,
            deviceId: 'kick_contraction_tcn',
            alertType: log.laborStageInference == LaborStageInference.activeLabor
                ? 'ACTIVE_LABOR_CADENCE'
                : 'REDUCED_FETAL_MOVEMENT',
            riskScore: 84.0,
            severity: RiskSeverity.critical,
            priorityTier: 'P0',
            notes:
                'Kicks: ${log.fetalKickCount}, Contractions: ${log.contractionCount} (avg ${log.avgContractionIntervalSec.toStringAsFixed(0)}s apart), Stage: ${log.laborStageInference.wireValue}',
            recordedAt: DateTime.now().toUtc(),
          ),
        ),
      );
    }
  }

  List<List<double>> _resampleAndRemoveBaseline(List<List<double>> xyz) {
    if (xyz.isEmpty) {
      return List.generate(windowSamples, (_) => [0.0, 0.0, 0.0]);
    }
    final resampled = List.generate(windowSamples, (i) {
      final idx = ((i * (xyz.length - 1)) / (windowSamples - 1)).round();
      final row = xyz[idx.clamp(0, xyz.length - 1)];
      return [row[0], row[1], row[2]];
    });

    // Remove DC mean per axis
    for (int axis = 0; axis < 3; axis++) {
      final mean = resampled.fold<double>(0.0, (s, r) => s + r[axis]) /
          resampled.length;
      for (final row in resampled) {
        row[axis] -= mean;
      }
    }
    return resampled;
  }

  int _zeroCrossings(List<double> vals) {
    int count = 0;
    for (int i = 1; i < vals.length; i++) {
      if ((vals[i - 1] < 0 && vals[i] >= 0) ||
          (vals[i - 1] >= 0 && vals[i] < 0)) {
        count++;
      }
    }
    return count;
  }
}
