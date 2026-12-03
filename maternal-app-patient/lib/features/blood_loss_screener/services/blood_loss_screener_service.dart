import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/color_calibration_processor.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Quantitative postpartum pad & lochia gravimetric vision screener.
///
/// Uses [ColorCalibrationProcessor] white-balance normalization +
/// `blood_loss_pad_cnn.tflite` on Android/iOS (with HSV hemoglobin-saturation
/// area integration fallback on Flutter Web), tracks rolling 24h cumulative mL,
/// and broadcasts P0 alerts when `cumulative24hMl >= 500 mL` or sepsis is flagged.
class BloodLossScreenerService {
  static final BloodLossScreenerService instance = BloodLossScreenerService._();
  BloodLossScreenerService._();

  static const String _modelAsset = 'assets/ml/blood_loss_pad_cnn.tflite';
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  // Rolling 24h entries keyed by patientId
  final Map<String, List<(DateTime, double)>> _rolling24h = {};

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('BloodLossScreenerService: TFLite fallback active: $e');
    }
  }

  /// Screens a calibrated maternity-pad image and computes per-pad volume (mL),
  /// lochia stage, and rolling 24-hour cumulative mL.
  Future<BloodLossGravimetricLog> screenPadBytes({
    required Uint8List imageBytes,
    String? patientId,
    bool recordInto24hHistory = true,
  }) async {
    await _ensureModelLoaded();

    final metrics = ColorCalibrationProcessor.processImageBytes(imageBytes) ??
        ColorCalibrationProcessor.analyzeMeanRgb(
          r01: 0.78,
          g01: 0.35,
          b01: 0.35,
        );

    final (hsvVolMl, hsvStage) = _estimateFromHsvSaturation(metrics);
    double estimatedVolMl = hsvVolMl;
    LochiaStage stage = hsvStage;

    if (_tflite.isLoaded &&
        TfliteBridge.isSupported &&
        metrics.patch64x64x3 != null) {
      try {
        final output = [List<double>.filled(6, 0.0)];
        _tflite.run([metrics.patch64x64x3!], output);
        final cnnVol = (output[0][0] * 400.0).clamp(5.0, 400.0);
        estimatedVolMl = 0.6 * cnnVol + 0.4 * hsvVolMl;
      } catch (e) {
        debugPrint('Blood Loss TFLite run failed, using HSV fallback: $e');
      }
    }

    final pid =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';
    final now = DateTime.now().toUtc();

    final double cumulative24h = recordInto24hHistory
        ? await _appendAndCompute24h(pid, now, estimatedVolMl)
        : estimatedVolMl;

    final bool pphAlert =
        cumulative24h >= 500.0 || stage == LochiaStage.septicOdorFlag;

    return BloodLossGravimetricLog(
      id: 'bl_${now.millisecondsSinceEpoch}',
      patientId: pid,
      recordedByUserId: LocalAuthService.currentUserId,
      capturedAt: now,
      estimatedVolumeMl: double.parse(estimatedVolMl.toStringAsFixed(1)),
      cumulative24hMl: double.parse(cumulative24h.toStringAsFixed(1)),
      lochiaStage: stage,
      referenceCalibrated: metrics.whiteBalanceCalibrated,
      pphAlertTriggered: pphAlert,
    );
  }

  /// Syncs to Supabase (`blood_loss_logs`) and broadcasts P0 alert if
  /// `cumulative24hMl >= 500.0` or `septicOdorFlag`.
  Future<void> saveAndSync(BloodLossGravimetricLog log) async {
    unawaited(
        SupabaseClinicalSyncService.instance.syncBloodLossGravimetricLog(log));

    if (log.pphAlertTriggered ||
        log.cumulative24hMl >= 500.0 ||
        log.lochiaStage == LochiaStage.septicOdorFlag) {
      final packet = MedMeshEmergencyPacket(
        alertId: 'bl_p0_${log.id}',
        patientId: log.patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        deviceId: 'blood_loss_pad_cnn',
        alertType: log.lochiaStage == LochiaStage.septicOdorFlag
            ? 'POSTPARTUM_SEPSIS_LOCHIA_ALERT'
            : 'POSTPARTUM_HEMORRHAGE_500ML',
        riskScore: 95.0,
        severity: RiskSeverity.critical,
        priorityTier: 'P0',
        notes:
            'Pad ${log.estimatedVolumeMl} mL (24h cumulative: ${log.cumulative24hMl} mL), Lochia: ${log.lochiaStage.displayLabel}',
        recordedAt: log.capturedAt,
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

  Future<double> getCumulative24hMl(String patientId) async {
    await _ensureLoadedFromPrefs(patientId);
    final cutoff = DateTime.now().toUtc().subtract(const Duration(hours: 24));
    final list = _rolling24h[patientId] ?? const [];
    return list
        .where((e) => e.$1.isAfter(cutoff))
        .fold<double>(0.0, (s, e) => s + e.$2);
  }

  Future<void> reset24hHistory(String patientId) async {
    _rolling24h.remove(patientId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('bl_24h_$patientId');
    } catch (_) {}
  }

  Future<double> _appendAndCompute24h(
    String patientId,
    DateTime ts,
    double volumeMl,
  ) async {
    await _ensureLoadedFromPrefs(patientId);
    final cutoff = ts.subtract(const Duration(hours: 24));
    final list = (_rolling24h[patientId] ?? [])
      ..removeWhere((e) => e.$1.isBefore(cutoff))
      ..add((ts, volumeMl));
    _rolling24h[patientId] = list;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'bl_24h_$patientId',
        jsonEncode(
          list
              .map((e) => {'ts': e.$1.toIso8601String(), 'ml': e.$2})
              .toList(),
        ),
      );
    } catch (_) {}

    return list.fold<double>(0.0, (s, e) => s + e.$2);
  }

  Future<void> _ensureLoadedFromPrefs(String patientId) async {
    if (_rolling24h.containsKey(patientId)) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('bl_24h_$patientId');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List;
      _rolling24h[patientId] = decoded
          .whereType<Map>()
          .map((e) => (
                DateTime.tryParse((e['ts'] ?? '').toString()) ??
                    DateTime.now().toUtc(),
                ((e['ml'] ?? 0) as num).toDouble(),
              ))
          .toList();
    } catch (_) {}
  }

  (double volMl, LochiaStage stage) _estimateFromHsvSaturation(
    CalibratedColorMetrics metrics,
  ) {
    final patch = metrics.patch64x64x3;
    if (patch == null) {
      return (45.0, LochiaStage.rubra);
    }

    int saturatedPixels = 0;
    int septicPixels = 0;
    double redDepthSum = 0.0;
    const int total = 64 * 64;

    for (final row in patch) {
      for (final px in row) {
        final r = px[0];
        final g = px[1];
        final b = px[2];
        final maxC = math.max(r, math.max(g, b));
        final minC = math.min(r, math.min(g, b));
        final sat = maxC > 1e-4 ? (maxC - minC) / maxC : 0.0;

        if (sat > 0.22 && maxC < 0.92) {
          saturatedPixels++;
          if (r > g && r > b) {
            redDepthSum += (r - (g + b) * 0.5).clamp(0.0, 1.0);
          }
          // Greenish/olive-brown shift indicates septic lochia risk
          if (g >= r * 0.80 && b < g * 0.65) {
            septicPixels++;
          }
        }
      }
    }

    final areaFrac = saturatedPixels / total;
    final avgRedDepth =
        saturatedPixels > 0 ? redDepthSum / saturatedPixels : 0.0;
    final double volMl =
        (10.0 + areaFrac * 240.0 + avgRedDepth * 140.0).clamp(10.0, 350.0);

    final LochiaStage stage;
    if (septicPixels > total * 0.12) {
      stage = LochiaStage.septicOdorFlag;
    } else if (volMl >= 145.0 || avgRedDepth >= 0.42) {
      stage = LochiaStage.hemorrhagic;
    } else if (avgRedDepth >= 0.22) {
      stage = LochiaStage.rubra;
    } else if (areaFrac >= 0.08) {
      stage = LochiaStage.serosa;
    } else {
      stage = LochiaStage.alba;
    }

    return (volMl, stage);
  }
}
