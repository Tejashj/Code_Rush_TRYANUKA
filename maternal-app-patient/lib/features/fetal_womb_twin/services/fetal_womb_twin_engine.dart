import 'dart:math' as math;

import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';

/// Reconstructs a 4D longitudinal timeline (`Week 12` -> current gestational
/// week -> `+72h` projected forecast) by fusing maternal vitals, BP drift,
/// anemia Hb, Doppler NST, kick/contraction logs, and DIPSI glycemic records.
class FetalWombTwinEngine {
  FetalWombTwinEngine._();
  static final FetalWombTwinEngine instance = FetalWombTwinEngine._();

  final Map<String, List<FetalWombTwinSnapshot>> _cachedTimelines = {};

  /// Pre-seeds historical trimester checkpoints (used by DemoCohortBootstrapper).
  void seedHistoricalTimeline(
    String patientId,
    List<FetalWombTwinSnapshot> timeline,
  ) {
    _cachedTimelines[patientId] = List<FetalWombTwinSnapshot>.from(timeline)
      ..sort((a, b) => a.gestationalWeeks.compareTo(b.gestationalWeeks));
  }

  List<FetalWombTwinSnapshot>? getCachedTimeline(String patientId) =>
      _cachedTimelines[patientId];

  /// Reconstructs the full longitudinal timeline from Week 12 to
  /// [currentGestationalWeeks] plus a `+72h` projected state.
  Future<List<FetalWombTwinSnapshot>> reconstructTimelineForPatient({
    required String patientId,
    int? currentGestationalWeeks,
    AnemiaScreeningResult? latestAnemia,
    DopplerNstResult? latestNst,
    FetalKickContractionLog? latestKickLog,
    MetabolicGlycemicLog? latestMetabolic,
    bool simulateTreatment = false,
    bool syncLatestToCloud = false,
  }) async {
    final readings =
        await PersonalBaselineEngine.instance.loadLast7DaysReadings(patientId);

    final latestReading = readings.isNotEmpty ? readings.last : null;
    final gaWeeks = ((currentGestationalWeeks ??
            latestReading?.gestationalWeek ??
            _inferDefaultGa(patientId))
        .clamp(12, 42))
        .toInt();

    final baseline = PersonalBaselineEngine.instance.computeBaselineFromReadings(
      readings,
      currentSystolic: latestReading?.systolicBp,
      currentDiastolic: latestReading?.diastolicBp,
      currentWeightKg: latestReading?.bodyWeight,
    );

    final metabolicLogs =
        MetabolicTrackerService.instance.getHistory(patientId);
    final resolvedMetabolic =
        latestMetabolic ?? (metabolicLogs.isNotEmpty ? metabolicLogs.first : null);

    final timeline = buildLongitudinalTimeline(
      patientId: patientId,
      currentGestationalWeeks: gaWeeks,
      vitalsHistory: readings,
      bpDriftDelta: baseline.bpDriftDelta,
      latestAnemia: latestAnemia,
      latestNst: latestNst,
      latestKickLog: latestKickLog,
      latestMetabolic: resolvedMetabolic,
      simulateTreatment: simulateTreatment,
    );

    if (!simulateTreatment) {
      _cachedTimelines[patientId] = timeline;
    }

    if (syncLatestToCloud && timeline.isNotEmpty) {
      await SupabaseClinicalSyncService.instance
          .syncFetalWombTwinSnapshot(timeline.last);
    }

    return timeline;
  }

  /// Pure deterministic longitudinal solver used both at runtime and in tests.
  List<FetalWombTwinSnapshot> buildLongitudinalTimeline({
    required String patientId,
    required int currentGestationalWeeks,
    List<VitalsReading> vitalsHistory = const [],
    double bpDriftDelta = 0.0,
    AnemiaScreeningResult? latestAnemia,
    DopplerNstResult? latestNst,
    FetalKickContractionLog? latestKickLog,
    MetabolicGlycemicLog? latestMetabolic,
    bool simulateTreatment = false,
    DateTime? now,
  }) {
    final ts = (now ?? DateTime.now().toUtc());
    final ga = currentGestationalWeeks.clamp(12, 42);
    final latestVitals = vitalsHistory.isNotEmpty ? vitalsHistory.last : null;

    // Extract raw maternal modifiers
    final rawSbp = latestVitals?.systolicBp ?? 114.0;
    final rawHb = latestAnemia?.estimatedHbGdl ?? latestVitals?.hemoglobin ?? 11.4;
    final rawFhr = latestNst?.baselineFhrBpm ??
        ((latestVitals?.fetalHeartRate ?? 0) > 60
            ? latestVitals!.fetalHeartRate
            : 142.0);
    final rawFasting = latestMetabolic?.fastingGlucoseMgDl ??
        latestVitals?.bloodGlucose ??
        90.0;
    final rawPp2h = latestMetabolic?.postprandial2hMgDl ?? 116.0;

    // Apply "What-If Treatment Simulator" normalization if enabled
    final effectiveSbp = simulateTreatment ? math.min(rawSbp, 118.0) : rawSbp;
    final effectiveDrift = simulateTreatment ? 0.0 : bpDriftDelta;
    final effectiveHb = simulateTreatment ? math.max(rawHb, 11.8) : rawHb;
    final effectivePp2h = simulateTreatment ? math.min(rawPp2h, 118.0) : rawPp2h;
    final effectiveFasting =
        simulateTreatment ? math.min(rawFasting, 90.0) : rawFasting;

    // Generate checkpoint weeks: 12, 16, 20, 24, 28, 32, ... up to current GA
    final weeks = <int>[];
    for (int w = 12; w < ga; w += 4) {
      weeks.add(w);
    }
    if (!weeks.contains(ga)) {
      weeks.add(ga);
    }

    final snapshots = <FetalWombTwinSnapshot>[];
    for (int i = 0; i < weeks.length; i++) {
      final w = weeks[i];
      final isCurrent = w == ga;
      final progress = weeks.length <= 1 ? 1.0 : i / (weeks.length - 1);

      // Historical trimesters reflect gradual emergence of current risk factors
      final stageDrift = isCurrent ? effectiveDrift : effectiveDrift * progress * 0.45;
      final stageSbp = isCurrent ? effectiveSbp : 112.0 + (effectiveSbp - 112.0) * progress * 0.5;
      final stageHb = isCurrent ? effectiveHb : 11.4 + (effectiveHb - 11.4) * progress * 0.65;

      snapshots.add(
        _solveSnapshot(
          id: '${patientId}_w$w${simulateTreatment ? '_tx' : ''}',
          patientId: patientId,
          recordedAt: ts.subtract(Duration(days: (ga - w) * 7)),
          gestationalWeeks: w,
          sbp: stageSbp,
          bpDriftDelta: stageDrift,
          hbGdl: stageHb,
          fhrBpm: isCurrent ? rawFhr : _baselineFhrForWeek(w),
          fastingGlucose: isCurrent ? effectiveFasting : 90.0,
          pp2hGlucose: isCurrent ? effectivePp2h : 115.0,
          kickLog: isCurrent ? latestKickLog : null,
          nstResult: isCurrent ? latestNst : null,
          isProjectedForecast: false,
          simulateTreatment: simulateTreatment,
        ),
      );
    }

    // Add +72h Projected Forecast state
    final currentSnap = snapshots.last;
    final projectedPerfusionDrift =
        (!simulateTreatment && (effectiveDrift >= 15.0 || effectiveSbp >= 140.0 || effectiveHb < 8.5))
            ? -6.0
            : (simulateTreatment ? 4.0 : 0.5);
    final projectedSnap = _solveSnapshot(
      id: '${patientId}_72h${simulateTreatment ? '_tx' : ''}',
      patientId: patientId,
      recordedAt: ts.add(const Duration(hours: 72)),
      gestationalWeeks: ga,
      sbp: effectiveSbp,
      bpDriftDelta: effectiveDrift,
      hbGdl: effectiveHb,
      fhrBpm: rawFhr,
      fastingGlucose: effectiveFasting,
      pp2hGlucose: effectivePp2h,
      kickLog: latestKickLog,
      nstResult: latestNst,
      isProjectedForecast: true,
      perfusionOffset: projectedPerfusionDrift,
      simulateTreatment: simulateTreatment,
      fallbackNotes: simulateTreatment
          ? '+72h Treatment Projection: BP & Hb correction restores placental flow to ${((currentSnap.placentalPerfusionScore + 4).clamp(0, 100)).toStringAsFixed(0)}%.'
          : null,
    );
    snapshots.add(projectedSnap);

    return snapshots;
  }

  FetalWombTwinSnapshot _solveSnapshot({
    required String id,
    required String patientId,
    required DateTime recordedAt,
    required int gestationalWeeks,
    required double sbp,
    required double bpDriftDelta,
    required double hbGdl,
    required double fhrBpm,
    required double fastingGlucose,
    required double pp2hGlucose,
    FetalKickContractionLog? kickLog,
    DopplerNstResult? nstResult,
    required bool isProjectedForecast,
    double perfusionOffset = 0.0,
    bool simulateTreatment = false,
    String? fallbackNotes,
  }) {
    final w = gestationalWeeks.clamp(8, 42).toDouble();

    // INTERGROWTH-21st / Hadlock median biometric curves (mm)
    double bpd = _clampDouble(
      -15.2 + 3.65 * w - 0.0235 * w * w,
      14.0,
      98.0,
    );
    double hc = _clampDouble(bpd * 3.62, 55.0, 355.0);
    double fl = _clampDouble(
      -20.5 + 2.75 * w - 0.009 * w * w,
      7.0,
      79.0,
    );
    double ac = _clampDouble(
      -42.0 + 9.25 * w + 0.015 * w * w,
      45.0,
      368.0,
    );

    // Placental Perfusion Score (0–100): penalized by HTN/BP drift & anemia
    double perfusion = 92.0;
    if (bpDriftDelta >= 15.0) {
      perfusion -= 18.0 + (bpDriftDelta - 15.0) * 0.8;
    } else if (bpDriftDelta >= 10.0) {
      perfusion -= 8.0;
    }
    if (sbp >= 140.0) {
      perfusion -= 16.0;
    } else if (sbp >= 130.0) {
      perfusion -= 7.0;
    }
    if (hbGdl < 7.0) {
      perfusion -= 24.0;
    } else if (hbGdl < 9.0) {
      perfusion -= 14.0;
    } else if (hbGdl < 10.5) {
      perfusion -= 6.0;
    }
    perfusion = _clampDouble(perfusion + perfusionOffset, 22.0, 99.0);

    // Growth percentile (0–100): restricted by low perfusion, elevated by DIPSI GDM
    double percentile = 52.0;
    if (perfusion < 75.0) {
      final deficit = (75.0 - perfusion) * 0.72;
      percentile -= deficit;
      ac *= (1.0 - (deficit / 320.0));
    }
    final bool hasGdm = fastingGlucose >= 95.0 || pp2hGlucose >= 135.0;
    if (hasGdm) {
      final boost = pp2hGlucose >= 155.0 ? 22.0 : 14.0;
      percentile += boost;
      ac *= 1.045;
    }
    percentile = _clampDouble(percentile, 5.0, 97.0);

    // Hadlock 4-parameter EFW (cm inputs)
    final hcCm = hc / 10.0;
    final acCm = ac / 10.0;
    final flCm = fl / 10.0;
    final log10Efw = 1.326 -
        0.00326 * acCm * flCm +
        0.0107 * hcCm +
        0.0438 * acCm +
        0.158 * flCm;
    final efwGrams = _clampDouble(math.pow(10, log10Efw).toDouble(), 12.0, 4800.0);

    // Amniotic Fluid Index (cm)
    double afi = 13.8;
    if (hasGdm) afi += 3.2;
    if (perfusion < 65.0) afi -= 2.8;
    afi = _clampDouble(afi, 5.5, 24.0);

    // Presentation: breech earlier in pregnancy, cephalic >= 32w unless noted
    final FetalPresentation presentation = w < 29
        ? FetalPresentation.breech
        : (patientId.contains('anitha')
            ? FetalPresentation.cephalic
            : FetalPresentation.cephalic);

    // Uterine tone from kick/contraction log
    final UterineToneState tone = switch (kickLog?.laborStageInference) {
      'active_labor' || 'prodromal' => UterineToneState.activeContraction,
      'braxton_hicks' => UterineToneState.braxtonHicks,
      _ => UterineToneState.relaxed,
    };

    // Movement activity level (0–100)
    double movement = 74.0;
    if (kickLog != null) {
      movement = kickLog.reducedMovementAlert
          ? 28.0
          : _clampDouble(kickLog.fetalKickCount * 6.5, 25.0, 96.0);
    } else if (perfusion < 62.0) {
      movement = 44.0;
    }

    // Clinical stage notes
    final notes = fallbackNotes ??
        _buildStageNotes(
          gestationalWeeks: gestationalWeeks,
          perfusion: perfusion,
          bpDriftDelta: bpDriftDelta,
          hbGdl: hbGdl,
          hasGdm: hasGdm,
          nstResult: nstResult,
          isProjectedForecast: isProjectedForecast,
          simulateTreatment: simulateTreatment,
        );

    return FetalWombTwinSnapshot(
      id: id,
      patientId: patientId,
      recordedAt: recordedAt,
      gestationalWeeks: gestationalWeeks,
      estimatedFetalWeightGrams: double.parse(efwGrams.toStringAsFixed(0)),
      growthPercentile: double.parse(percentile.toStringAsFixed(1)),
      biparietalDiameterMm: double.parse(bpd.toStringAsFixed(1)),
      headCircumferenceMm: double.parse(hc.toStringAsFixed(1)),
      abdominalCircumferenceMm: double.parse(ac.toStringAsFixed(1)),
      femurLengthMm: double.parse(fl.toStringAsFixed(1)),
      fetalHeartRateBpm: double.parse(fhrBpm.toStringAsFixed(0)),
      placentalPerfusionScore: double.parse(perfusion.toStringAsFixed(1)),
      amnioticFluidIndexCm: double.parse(afi.toStringAsFixed(1)),
      fetalPresentation: presentation,
      uterineToneState: tone,
      movementActivityLevel: double.parse(movement.toStringAsFixed(0)),
      clinicalStageNotes: notes,
      isProjectedForecast: isProjectedForecast,
    );
  }

  String _buildStageNotes({
    required int gestationalWeeks,
    required double perfusion,
    required double bpDriftDelta,
    required double hbGdl,
    required bool hasGdm,
    DopplerNstResult? nstResult,
    required bool isProjectedForecast,
    required bool simulateTreatment,
  }) {
    final prefix = isProjectedForecast
        ? '+72h Forecast (W$gestationalWeeks)'
        : 'Week $gestationalWeeks';
    if (simulateTreatment) {
      return '$prefix: Simulated BP & Hb correction restores uterine-placental perfusion (${perfusion.toStringAsFixed(0)}%).';
    }
    if (bpDriftDelta >= 15.0) {
      return '$prefix: Maternal BP drift (+${bpDriftDelta.toStringAsFixed(0)} mmHg) narrows spiral artery perfusion (${perfusion.toStringAsFixed(0)}%).';
    }
    if (hbGdl < 8.0) {
      return '$prefix: Severe anemia (Hb ${hbGdl.toStringAsFixed(1)} g/dL) reduces O2 delivery; IUGR & IV Iron Sucrose watch.';
    }
    if (hasGdm) {
      return '$prefix: Elevated DIPSI glucose shifts fetal AC & growth percentile upward.';
    }
    if (nstResult?.nstClassification == 'deceleration_alert') {
      return '$prefix: Doppler NST deceleration alert — urgent obstetric review advised.';
    }
    return '$prefix: Physiologic fetal biometry, reassuring umbilical flow (${perfusion.toStringAsFixed(0)}%), and reactive tone.';
  }

  double _baselineFhrForWeek(int w) {
    if (w <= 16) return 154.0;
    if (w <= 24) return 148.0;
    if (w <= 32) return 144.0;
    return 140.0;
  }

  int _inferDefaultGa(String patientId) {
    if (patientId.contains('meena')) return 28;
    if (patientId.contains('anitha')) return 40;
    if (patientId.contains('divya')) return 36;
    return 34;
  }

  double _clampDouble(double value, double min, double max) =>
      value.clamp(min, max).toDouble();
}
