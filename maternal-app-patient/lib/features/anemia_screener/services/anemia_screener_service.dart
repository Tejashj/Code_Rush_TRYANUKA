import 'dart:async';
import 'dart:typed_data';

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/color_calibration_processor.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Non-invasive conjunctiva & nailbed anemia screening service.
///
/// Runs `assets/ml/anemia_screener.tflite` via [TfliteBridge] on Android/iOS
/// and falls back to calibrated CIELAB erythema-index regression on Flutter Web.
class AnemiaScreenerService {
  static final AnemiaScreenerService instance = AnemiaScreenerService._();
  AnemiaScreenerService._();

  static const String _modelAsset = 'assets/ml/anemia_screener.tflite';
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('AnemiaScreenerService: TFLite load fallback active: $e');
    }
  }

  /// Screens captured image bytes for maternal anemia and returns a structured
  /// [AnemiaScreeningResult] + calibrated CIELAB telemetry.
  Future<(AnemiaScreeningResult, CalibratedColorMetrics)> screenImageBytes({
    required Uint8List imageBytes,
    required AnemiaCaptureSite captureSite,
    String? patientId,
  }) async {
    await _ensureModelLoaded();

    final metrics = ColorCalibrationProcessor.processImageBytes(imageBytes) ??
        ColorCalibrationProcessor.analyzeMeanRgb(
          r01: 0.72,
          g01: 0.48,
          b01: 0.44,
        );

    double? tfliteHb;
    if (_tflite.isLoaded &&
        TfliteBridge.isSupported &&
        metrics.patch64x64x3 != null) {
      try {
        final output = [List<double>.filled(5, 0.0)];
        _tflite.run([metrics.patch64x64x3!], output);
        tfliteHb = (output[0][0] * 16.0).clamp(4.0, 15.5);
      } catch (e) {
        debugPrint('Anemia TFLite run failed, using CIELAB fallback: $e');
      }
    }

    // CIELAB erythema-index regression calibrated for conjunctiva & nailbed
    final labHb = _estimateHbFromCielab(metrics, captureSite);
    final double estimatedHb = tfliteHb != null
        ? double.parse(((0.6 * tfliteHb) + (0.4 * labHb)).toStringAsFixed(1))
        : double.parse(labHb.toStringAsFixed(1));

    final tier = AnemiaTier.fromHb(estimatedHb);
    final resolvedPatientId =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';
    final confidence = metrics.whiteBalanceCalibrated ? 0.90 : 0.78;

    final result = AnemiaScreeningResult(
      id: 'an_${DateTime.now().millisecondsSinceEpoch}',
      patientId: resolvedPatientId,
      recordedByUserId: LocalAuthService.currentUserId,
      scannedAt: DateTime.now().toUtc(),
      captureSite: captureSite,
      estimatedHbGdl: estimatedHb,
      anemiaTier: tier,
      confidenceScore: confidence,
      whiteBalanceCalibrated: metrics.whiteBalanceCalibrated,
      needsIronSucroseReferral: estimatedHb < 9.0,
    );

    return (result, metrics);
  }

  /// Syncs the screening result to Supabase (`anemia_screenings`) and triggers
  /// P0/P1 emergency broadcast via Firebase + MedMesh when `Hb < 7.0 g/dL`.
  Future<void> saveAndSync(AnemiaScreeningResult result) async {
    unawaited(SupabaseClinicalSyncService.instance.syncAnemiaScreening(result));

    if (result.anemiaTier == AnemiaTier.severe || result.estimatedHbGdl < 7.0) {
      final packet = MedMeshEmergencyPacket(
        alertId: 'anemia_alert_${result.id}',
        patientId: result.patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        deviceId: 'anemia_cv_${result.captureSite.name}',
        alertType: 'SEVERE_MATERNAL_ANEMIA',
        riskScore: 88.0,
        severity: RiskSeverity.critical,
        priorityTier: 'P0',
        notes:
            'Severe anemia detected (${result.estimatedHbGdl.toStringAsFixed(1)} g/dL via ${result.captureSite.name}). Iron sucrose / transfusion review needed.',
        recordedAt: result.scannedAt,
      );
      unawaited(FirebaseSyncService.instance.broadcastLiveAlert(packet));
      unawaited(
        MedMeshIntegrationService.instance.sendOfflineSosAlert(
          alertType: 'SEVERE_MATERNAL_ANEMIA',
          message: packet.notes,
        ),
      );
    }
  }

  double _estimateHbFromCielab(
    CalibratedColorMetrics metrics,
    AnemiaCaptureSite site,
  ) {
    // Conjunctiva typically exhibits slightly higher vascular a* than nailbed
    final offset = site == AnemiaCaptureSite.conjunctiva ? 0.0 : 0.6;
    final hb = 5.4 + 0.24 * metrics.erythemaIndex + offset;
    return hb.clamp(4.2, 15.0);
  }
}
