import 'dart:async';

import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Feature #10: DIPSI Gestational Diabetes (GDM) & Thyroid Metabolic Tracker.
///
/// Evaluates Fasting (< 95 mg/dL), 1-Hour, and 2-Hour Postprandial (< 120 mg/dL)
/// blood glucose, 75g OGTT flag, and pregnancy TSH (mIU/L). Feeds glycemic spikes
/// into [DigitalTwinService] and syncs to Supabase (`metabolic_glycemic_logs`).
class MetabolicTrackerService {
  static final MetabolicTrackerService instance = MetabolicTrackerService._();
  MetabolicTrackerService._();

  final Map<String, List<MetabolicGlycemicLog>> _historyByPatient = {};

  /// Pregnancy glycemic thresholds (DIPSI / IADPSG).
  static const double fastingLimitMgDl = 95.0;
  static const double pp1hLimitMgDl = 180.0;
  static const double pp2hLimitMgDl = 120.0;
  static const double dipsiOgtt2hThresholdMgDl = 140.0;
  static const double pregnancyTshUpperMiuL = 3.0;

  /// Pure classifier for DIPSI / IADPSG gestational diabetes risk tiers.
  GdmRiskTier classifyGdmRisk({
    required double fastingGlucoseMgDl,
    double? postprandial1hMgDl,
    required double postprandial2hMgDl,
    required bool ogtt75gFlag,
    double? tshMiuL,
  }) {
    final severePp1h =
        postprandial1hMgDl != null && postprandial1hMgDl >= 200.0;
    if (fastingGlucoseMgDl >= 105.0 ||
        postprandial2hMgDl >= 160.0 ||
        severePp1h ||
        (ogtt75gFlag && postprandial2hMgDl >= 160.0)) {
      return GdmRiskTier.gdmInsulinReview;
    }

    final elevatedPp1h =
        postprandial1hMgDl != null && postprandial1hMgDl >= pp1hLimitMgDl;
    if (fastingGlucoseMgDl >= fastingLimitMgDl ||
        postprandial2hMgDl >= pp2hLimitMgDl ||
        elevatedPp1h ||
        (ogtt75gFlag && postprandial2hMgDl >= dipsiOgtt2hThresholdMgDl)) {
      return GdmRiskTier.borderlineDietControl;
    }

    return GdmRiskTier.normal;
  }

  bool isTshElevated(double? tshMiuL) =>
      tshMiuL != null && tshMiuL >= pregnancyTshUpperMiuL;

  /// Returns cached history for [patientId], seeding realistic Chiguru baseline
  /// trends if none exist yet so charts render immediately offline.
  List<MetabolicGlycemicLog> getHistory(String patientId) {
    return List.unmodifiable(
      _historyByPatient.putIfAbsent(
        patientId,
        () => _seedChiguruHistory(patientId),
      ),
    );
  }

  /// Fetches recent logs from Supabase if configured, merging into local cache.
  Future<List<MetabolicGlycemicLog>> fetchHistory(String patientId) async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client
            .from(ChiguruSchema.metabolicGlycemicLogsTable)
            .select()
            .eq('patient_id', patientId)
            .order('recorded_at', ascending: false)
            .limit(20);
        final parsed = (rows as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(MetabolicGlycemicLog.fromJson)
            .toList();
        if (parsed.isNotEmpty) {
          _historyByPatient[patientId] = parsed;
        }
      } catch (e) {
        debugPrint('MetabolicTrackerService fetchHistory fallback: $e');
      }
    }
    return getHistory(patientId);
  }

  /// Logs a new glycemic & thyroid reading, updates Digital Twin on spikes,
  /// and syncs to Supabase (`metabolic_glycemic_logs`).
  Future<MetabolicGlycemicLog> logReading({
    String? patientId,
    required double fastingGlucoseMgDl,
    double? postprandial1hMgDl,
    required double postprandial2hMgDl,
    required bool ogtt75gFlag,
    double? tshMiuL,
    int? dietaryAdherenceScore,
    IClinicalSyncService? syncService,
    bool syncToCloud = true,
    bool updateDigitalTwin = true,
  }) async {
    final resolvedPatientId =
        patientId ?? LocalAuthService.effectivePatientId ?? 'pat_chiguru_001';
    final tier = classifyGdmRisk(
      fastingGlucoseMgDl: fastingGlucoseMgDl,
      postprandial1hMgDl: postprandial1hMgDl,
      postprandial2hMgDl: postprandial2hMgDl,
      ogtt75gFlag: ogtt75gFlag,
      tshMiuL: tshMiuL,
    );

    final log = MetabolicGlycemicLog(
      id: 'gdm_${resolvedPatientId}_${DateTime.now().millisecondsSinceEpoch}',
      patientId: resolvedPatientId,
      recordedByUserId: LocalAuthService.currentUserId,
      recordedAt: DateTime.now().toUtc(),
      fastingGlucoseMgDl: double.parse(fastingGlucoseMgDl.toStringAsFixed(1)),
      postprandial1hMgDl: postprandial1hMgDl != null
          ? double.parse(postprandial1hMgDl.toStringAsFixed(1))
          : 0.0,
      postprandial2hMgDl: double.parse(postprandial2hMgDl.toStringAsFixed(1)),
      ogtt75gFlag: ogtt75gFlag,
      tshMiuL:
          tshMiuL != null ? double.parse(tshMiuL.toStringAsFixed(2)) : 0.0,
      gdmRiskTier: tier,
      dietaryAdherenceScore: (dietaryAdherenceScore ?? 85).toDouble(),
    );

    final list = _historyByPatient.putIfAbsent(
      resolvedPatientId,
      () => _seedChiguruHistory(resolvedPatientId),
    );
    list.insert(0, log);

    if (syncToCloud) {
      final sync = syncService ?? SupabaseClinicalSyncService.instance;
      unawaited(sync.syncMetabolicGlycemicLog(log));
    }

    if (updateDigitalTwin &&
        (tier != GdmRiskTier.normal || isTshElevated(tshMiuL))) {
      final metabolicStressScore =
          tier == GdmRiskTier.gdmInsulinReview ? 0.68 : 0.45;
      unawaited(
        DigitalTwinService.instance.evaluatePatient(
          patientId: resolvedPatientId,
          subjectiveScore: metabolicStressScore,
          syncToCloud: syncToCloud,
        ),
      );

      if (tier == GdmRiskTier.gdmInsulinReview && syncToCloud) {
        unawaited(
          FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'gdm_alert_${log.id}',
              patientId: resolvedPatientId,
              recordedByUserId: LocalAuthService.currentUserId,
              district: LocalAuthService.activePatientDistrict,
              deviceId: 'metabolic_dipsi_tracker',
              alertType: 'GDM_INSULIN_REVIEW',
              riskScore: 76.0,
              severity: RiskSeverity.high,
              priorityTier: 'P1',
              notes:
                  'DIPSI/GDM spike: Fasting ${log.fastingGlucoseMgDl} mg/dL, 2h PP ${log.postprandial2hMgDl} mg/dL',
              recordedAt: log.recordedAt,
            ),
          ),
        );
      }
    }

    return log;
  }

  /// Watches doctor MNT / Insulin orders for this patient from Firebase RTDB.
  Stream<Map<String, dynamic>?> watchDoctorMetabolicOrder(String patientId) {
    final district = LocalAuthService.activePatientDistrict;
    return FirebaseSyncService.instance.watchDoctorInstruction(
      district: district,
      patientId: patientId,
    );
  }

  List<MetabolicGlycemicLog> _seedChiguruHistory(String patientId) {
    final now = DateTime.now().toUtc();
    return [
      MetabolicGlycemicLog(
        id: 'seed_gdm_${patientId}_1',
        patientId: patientId,
        recordedAt: now.subtract(const Duration(days: 1)),
        fastingGlucoseMgDl: 94.0,
        postprandial1hMgDl: 158.0,
        postprandial2hMgDl: 124.0,
        ogtt75gFlag: false,
        tshMiuL: 2.4,
        gdmRiskTier: GdmRiskTier.borderlineDietControl,
        dietaryAdherenceScore: 82,
      ),
      MetabolicGlycemicLog(
        id: 'seed_gdm_${patientId}_2',
        patientId: patientId,
        recordedAt: now.subtract(const Duration(days: 2)),
        fastingGlucoseMgDl: 91.0,
        postprandial1hMgDl: 146.0,
        postprandial2hMgDl: 118.0,
        ogtt75gFlag: false,
        tshMiuL: 2.3,
        gdmRiskTier: GdmRiskTier.normal,
        dietaryAdherenceScore: 88,
      ),
      MetabolicGlycemicLog(
        id: 'seed_gdm_${patientId}_3',
        patientId: patientId,
        recordedAt: now.subtract(const Duration(days: 4)),
        fastingGlucoseMgDl: 89.0,
        postprandial1hMgDl: 142.0,
        postprandial2hMgDl: 114.0,
        ogtt75gFlag: true,
        tshMiuL: 2.2,
        gdmRiskTier: GdmRiskTier.normal,
        dietaryAdherenceScore: 90,
      ),
      MetabolicGlycemicLog(
        id: 'seed_gdm_${patientId}_4',
        patientId: patientId,
        recordedAt: now.subtract(const Duration(days: 6)),
        fastingGlucoseMgDl: 92.0,
        postprandial1hMgDl: 151.0,
        postprandial2hMgDl: 117.0,
        ogtt75gFlag: false,
        tshMiuL: 2.3,
        gdmRiskTier: GdmRiskTier.normal,
        dietaryAdherenceScore: 85,
      ),
    ];
  }
}
