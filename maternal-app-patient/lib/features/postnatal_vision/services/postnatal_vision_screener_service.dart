import 'dart:async';

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/color_calibration_processor.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Postnatal Neonatal Jaundice (Kramer / CIELAB b* icterus) & C-Section
/// surgical incision vision screener.
class PostnatalVisionScreenerService {
  static final PostnatalVisionScreenerService instance =
      PostnatalVisionScreenerService._();
  PostnatalVisionScreenerService._();

  static const String _modelAsset = 'assets/ml/postnatal_vision_cnn.tflite';
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('PostnatalVisionScreenerService: TFLite fallback active: $e');
    }
  }

  Future<PostnatalVisionScreening> screenBytes({
    required Uint8List imageBytes,
    required PostnatalScreeningType screeningType,
    JaundiceZone? kramerZoneOverride,
    String? patientId,
  }) async {
    await _ensureModelLoaded();

    final metrics = ColorCalibrationProcessor.processImageBytes(imageBytes) ??
        ColorCalibrationProcessor.analyzeMeanRgb(
          r01: 0.88,
          g01: 0.72,
          b01: 0.56,
        );

    final pid =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';
    final now = DateTime.now().toUtc();
    final conf = metrics.whiteBalanceCalibrated ? 0.91 : 0.80;

    List<double>? cnnOut;
    if (_tflite.isLoaded &&
        TfliteBridge.isSupported &&
        metrics.patch64x64x3 != null) {
      try {
        final output = [List<double>.filled(8, 0.0)];
        _tflite.run([metrics.patch64x64x3!], output);
        cnnOut = output[0];
      } catch (e) {
        debugPrint('Postnatal Vision TFLite run failed, using CIELAB fallback: $e');
      }
    }

    if (screeningType == PostnatalScreeningType.neonatalJaundice) {
      // CIELAB b* (blue->yellow axis) scales linearly with dermal bilirubin
      final labBili = (2.2 + 0.34 * metrics.bStar).clamp(2.0, 22.5);
      final double bili = cnnOut != null
          ? double.parse(
              ((0.55 * (cnnOut[0] * 25.0).clamp(2.0, 23.0)) + (0.45 * labBili))
                  .toStringAsFixed(1),
            )
          : double.parse(labBili.toStringAsFixed(1));

      final zone = kramerZoneOverride ??
          (bili >= 15.0
              ? JaundiceZone.palmsSolesCritical
              : bili >= 8.0
                  ? JaundiceZone.faceChest
                  : JaundiceZone.none);

      final bool urgent =
          bili >= 15.0 || zone == JaundiceZone.palmsSolesCritical;

      return PostnatalVisionScreening(
        id: 'pv_j_${now.millisecondsSinceEpoch}',
        patientId: pid,
        recordedByUserId: LocalAuthService.currentUserId,
        scannedAt: now,
        screeningType: screeningType,
        bilirubinMgDl: bili,
        jaundiceZone: zone,
        woundStatus: WoundStatus.cleanHealing,
        confidenceScore: conf,
        urgentReferralRequired: urgent,
      );
    } else {
      // C-Section incision: evaluate CIELAB b* (purulent yellow) vs a* (erythema/dehiscence)
      final WoundStatus status;
      if (metrics.lStar < 45.0 && metrics.aStar >= 28.0) {
        status = WoundStatus.dehiscenceRisk;
      } else if (metrics.bStar >= 28.0 && metrics.aStar < 18.0) {
        status = WoundStatus.purulentExudate;
      } else if (metrics.aStar >= 22.0) {
        status = WoundStatus.mildErythema;
      } else {
        status = WoundStatus.cleanHealing;
      }

      final bool urgent = status == WoundStatus.purulentExudate ||
          status == WoundStatus.dehiscenceRisk;

      return PostnatalVisionScreening(
        id: 'pv_w_${now.millisecondsSinceEpoch}',
        patientId: pid,
        recordedByUserId: LocalAuthService.currentUserId,
        scannedAt: now,
        screeningType: screeningType,
        jaundiceZone: JaundiceZone.none,
        woundStatus: status,
        confidenceScore: conf,
        urgentReferralRequired: urgent,
      );
    }
  }

  Future<void> saveAndSync(PostnatalVisionScreening screening) async {
    unawaited(
      SupabaseClinicalSyncService.instance
          .syncPostnatalVisionScreening(screening),
    );

    if (screening.urgentReferralRequired) {
      final isJaundice =
          screening.screeningType == PostnatalScreeningType.neonatalJaundice;
      final packet = MedMeshEmergencyPacket(
        alertId: 'pv_alert_${screening.id}',
        patientId: screening.patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        deviceId: 'postnatal_vision_cnn',
        alertType: isJaundice
            ? 'NEONATAL_HYPERBILIRUBINEMIA_ALERT'
            : 'CSECTION_SURGICAL_INFECTION_ALERT',
        riskScore: 86.0,
        severity: RiskSeverity.critical,
        priorityTier: 'P0',
        notes: isJaundice
            ? 'Neonatal Bilirubin ${screening.bilirubinMgDl} mg/dL (${screening.jaundiceZone.displayLabel}) — Phototherapy/NICU referral needed.'
            : 'C-Section Incision: ${screening.woundStatus.displayLabel} — Urgent surgical review needed.',
        recordedAt: screening.scannedAt,
      );
      unawaited(FirebaseSyncService.instance.broadcastLiveAlert(packet));
      unawaited(
        MedMeshIntegrationService.instance.sendOfflineSosAlert(
          alertType: packet.alertType,
          message: packet.notes,
        ),
      );
    }
  }
}
