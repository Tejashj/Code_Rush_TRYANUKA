import 'dart:async';

import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/domain/digital_twin_snapshot.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/services/fetal_womb_twin_engine.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum OrganRiskTier {
  normal('Normal'),
  watch('Watch'),
  elevatedRisk('Elevated Risk');

  const OrganRiskTier(this.label);
  final String label;
}

class UserDigitalTwinState {
  const UserDigitalTwinState({
    required this.uid,
    required this.hasRecords,
    required this.assessment,
    required this.organSystems,
    required this.vitalAnomalyScore,
    required this.fetalTriageStatus,
    required this.latestChangeAttribution,
    required this.updatedAt,
  });

  final String uid;
  final bool hasRecords;
  final DigitalTwinAssessment assessment;
  final Map<String, OrganRiskTier> organSystems;
  final double vitalAnomalyScore;
  final String fetalTriageStatus;
  final String latestChangeAttribution;
  final DateTime updatedAt;
}

class Fetal4DState {
  const Fetal4DState({
    required this.uid,
    required this.gestationalWeek,
    required this.gestationalDay,
    required this.fetalPresentation,
    required this.fhrBpm,
    required this.kickRatePerHr,
    required this.contractionIntensityPct,
    required this.syncedWithUserRecord,
    required this.timeline,
  });

  final String uid;
  final int gestationalWeek;
  final int gestationalDay;
  final String fetalPresentation;
  final double fhrBpm;
  final double kickRatePerHr;
  final double contractionIntensityPct;
  final bool syncedWithUserRecord;
  final List<FetalWombTwinSnapshot> timeline;
}

/// Per-user reactive repository that binds both the 72-Hour Maternal Digital Twin
/// and the 4D Fetal Visualization to the authenticated user's (`uid`) backend streams.
class UserDigitalTwinRepository extends ChangeNotifier {
  UserDigitalTwinRepository._() {
    LocalAuthService.activePatientNotifier.addListener(_onActiveUserChanged);
  }

  static final UserDigitalTwinRepository instance = UserDigitalTwinRepository._();

  final Map<String, UserDigitalTwinState> _twinCache = {};
  final Map<String, Fetal4DState> _fetalCache = {};
  final Map<String, String> _lastAttributionByUid = {};

  RealtimeChannel? _channel;
  String? _subscribedUid;
  Timer? _debounceTimer;
  bool _isEvaluating = false;

  // Live ESP32 telemetry overrides for the active user session
  double? _liveKickRatePerHr;
  double? _liveContractionIntensityPct;

  String get currentUid =>
      LocalAuthService.effectivePatientId ?? 'local_patient';

  UserDigitalTwinState? stateFor(String uid) => _twinCache[uid];
  Fetal4DState? fetalStateFor(String uid) => _fetalCache[uid];

  void _onActiveUserChanged() {
    final uid = currentUid;
    _subscribeRealtimeForUser(uid);
    unawaited(refreshForUser(uid, attribution: 'Switched to user profile $uid'));
  }

  /// Ensures realtime backend listeners are active for [uid] and triggers an
  /// immediate evaluation if not yet cached.
  Future<void> bindUser(String uid) async {
    if (_subscribedUid != uid) {
      _subscribeRealtimeForUser(uid);
    }
    if (!_twinCache.containsKey(uid) || !_fetalCache.containsKey(uid)) {
      await refreshForUser(uid);
    }
  }

  /// Called whenever a backend record or ESP32 session updates for [uid].
  /// Uses a 300 ms debounce + loop guard so persisting forecasts never loops.
  void notifyBackendRecordChanged({
    String? uid,
    required String attribution,
    double? kickRatePerHr,
    double? contractionIntensityPct,
  }) {
    final targetUid = uid ?? currentUid;
    _lastAttributionByUid[targetUid] = attribution;
    if (kickRatePerHr != null) _liveKickRatePerHr = kickRatePerHr;
    if (contractionIntensityPct != null) {
      _liveContractionIntensityPct = contractionIntensityPct;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(refreshForUser(targetUid, attribution: attribution));
    });
  }

  void _subscribeRealtimeForUser(String uid) {
    _subscribedUid = uid;
    final client = SupabaseService.clientOrNull;
    if (client == null) return;

    try {
      _channel?.unsubscribe();
      _channel = client
          .channel('chiguru_twin_$uid')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: ChiguruSchema.vitalsLogsTable,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'patient_id',
              value: uid,
            ),
            callback: (payload) {
              final rec = payload.newRecord;
              final sys = rec['systolic_bp'];
              final dia = rec['diastolic_bp'];
              final attr = (sys != null && dia != null)
                  ? 'Updated from backend vitals ($sys/$dia mmHg)'
                  : 'Updated from backend vitals entry';
              notifyBackendRecordChanged(uid: uid, attribution: attr);
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: ChiguruSchema.subjectiveCheckinsTable,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'patient_id',
              value: uid,
            ),
            callback: (_) {
              notifyBackendRecordChanged(
                uid: uid,
                attribution: 'Updated from backend symptom check-in',
              );
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('UserDigitalTwinRepository realtime subscribe skipped: $e');
    }
  }

  Future<void> refreshForUser(
    String uid, {
    String? attribution,
    bool simulateTreatment = false,
  }) async {
    if (_isEvaluating) return;
    _isEvaluating = true;
    try {
      final readings =
          await PersonalBaselineEngine.instance.loadLast7DaysReadings(uid);
      final metabolic = MetabolicTrackerService.instance.getHistory(uid);
      final hasRecords = readings.isNotEmpty || metabolic.isNotEmpty;

      final assessment = await DigitalTwinService.instance.evaluatePatient(
        patientId: uid,
        syncToCloud: false, // Loop-guard: never re-trigger backend listeners here
      );

      final latest = readings.isNotEmpty ? readings.last : null;
      final latestMet = metabolic.isNotEmpty ? metabolic.first : null;
      final organSystems = _computeOrganSystems(
        latest: latest,
        latestMetabolic: latestMet,
        assessment: assessment,
      );

      final anomalyScore =
          (assessment.forecast.preeclampsiaRisk72h / 100.0).clamp(0.0, 1.0);
      final triage = anomalyScore >= 0.65
          ? 'Urgent'
          : (anomalyScore >= 0.35 ? 'Monitor' : 'Normal');

      final defaultAttr = latest != null
          ? 'Latest record: BP ${latest.systolicBp.toStringAsFixed(0)}/${latest.diastolicBp.toStringAsFixed(0)} mmHg, '
              'Weight ${latest.bodyWeight.toStringAsFixed(1)} kg'
          : 'No backend clinical records logged yet';

      _twinCache[uid] = UserDigitalTwinState(
        uid: uid,
        hasRecords: hasRecords,
        assessment: assessment,
        organSystems: organSystems,
        vitalAnomalyScore: anomalyScore,
        fetalTriageStatus: triage,
        latestChangeAttribution:
            attribution ?? _lastAttributionByUid[uid] ?? defaultAttr,
        updatedAt: DateTime.now(),
      );

      final timeline =
          await FetalWombTwinEngine.instance.reconstructTimelineForPatient(
        patientId: uid,
        latestMetabolic: latestMet,
        simulateTreatment: simulateTreatment,
        syncLatestToCloud: false,
      );

      final currentSnap = timeline.length >= 2
          ? timeline[timeline.length - 2]
          : (timeline.isNotEmpty ? timeline.last : null);
      final gaWeeks = latest?.gestationalWeek.toInt() ??
          currentSnap?.gestationalWeeks ??
          28;
      final presentation = switch (currentSnap?.fetalPresentation) {
        FetalPresentation.breech => 'Breech',
        FetalPresentation.transverse => 'Transverse',
        _ => 'Cephalic',
      };
      final fhr = latest?.fetalHeartRate ?? currentSnap?.fetalHeartRateBpm ?? 140.0;
      final synced = latest != null && latest.fetalHeartRate > 0;

      _fetalCache[uid] = Fetal4DState(
        uid: uid,
        gestationalWeek: gaWeeks,
        gestationalDay: 0,
        fetalPresentation: presentation,
        fhrBpm: fhr,
        kickRatePerHr: _liveKickRatePerHr ??
            ((currentSnap?.movementActivityLevel ?? 0.7) * 12.0),
        contractionIntensityPct: _liveContractionIntensityPct ?? 0.0,
        syncedWithUserRecord: synced,
        timeline: timeline,
      );

      notifyListeners();
    } finally {
      _isEvaluating = false;
    }
  }

  Map<String, OrganRiskTier> _computeOrganSystems({
    required VitalsReading? latest,
    required MetabolicGlycemicLog? latestMetabolic,
    required DigitalTwinAssessment assessment,
  }) {
    OrganRiskTier tierFor(bool elevated, bool watch) {
      if (elevated) return OrganRiskTier.elevatedRisk;
      if (watch) return OrganRiskTier.watch;
      return OrganRiskTier.normal;
    }

    final sys = latest?.systolicBp ?? 116.0;
    final dia = latest?.diastolicBp ?? 74.0;
    final hb = latest?.hemoglobin ?? 12.0;
    final protein = latest?.urineProtein ?? 0.0;
    final ogtt = latestMetabolic?.postprandial2hMgDl ?? 110.0;
    final tsh = latestMetabolic?.tshMiuL ?? 1.8;

    return {
      'Cardiovascular': tierFor(
        sys >= 140 || dia >= 90,
        sys >= 130 || dia >= 85 || assessment.baseline.hasPersonalDriftAlert,
      ),
      'Hematologic': tierFor(hb < 9.0, hb < 11.0),
      'Metabolic': tierFor(ogtt >= 140 || tsh >= 4.0, ogtt >= 120 || tsh >= 2.5),
      'Uteroplacental': tierFor(
        assessment.forecast.pretermRisk72h >= 60,
        assessment.forecast.pretermRisk72h >= 35,
      ),
      'Neuro-Renal': tierFor(
        protein >= 2.0 || assessment.forecast.preeclampsiaRisk72h >= 65,
        protein >= 1.0 || assessment.forecast.preeclampsiaRisk72h >= 35,
      ),
    };
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _channel?.unsubscribe();
    LocalAuthService.activePatientNotifier.removeListener(_onActiveUserChanged);
    super.dispose();
  }
}
