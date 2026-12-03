import 'package:chiguru_app_interface/core/services/asha_cohort_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/services/fetal_womb_twin_engine.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Seeds a pitch-ready offline Malnad maternal cohort under ASHA Kavitha
/// (Thirthahalli PHC) whenever Supabase is unconfigured or unreachable, so
/// hackathon judges testing Web or Android APK without cloud credentials
/// immediately experience live 72h Digital Twin trajectories and clinical cases.
class DemoCohortBootstrapper {
  DemoCohortBootstrapper._();

  static const String demoAshaWorkerId = 'asha_kavitha_thirthahalli';
  static const String demoAshaWorkerName = 'Kavitha (Thirthahalli PHC)';

  static bool _seeded = false;
  static bool get isSeeded => _seeded;

  static List<MaternalProfile> buildDemoCohort({DateTime? now}) {
    final ts = (now ?? DateTime.now().toUtc());
    return [
      MaternalProfile(
        id: 'pat_lakshmi_bai',
        role: ChiguruUserRole.patient,
        fullName: 'Lakshmi Bai (34w)',
        phoneNumber: '+91-94480-11201',
        weightKg: 64.0,
        ashaWorkerId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        gestationalWeek: 34,
        createdAt: ts.subtract(const Duration(days: 60)),
      ),
      MaternalProfile(
        id: 'pat_meena_kumari',
        role: ChiguruUserRole.patient,
        fullName: 'Meena Kumari (28w)',
        phoneNumber: '+91-94480-11202',
        weightKg: 51.5,
        ashaWorkerId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        gestationalWeek: 28,
        createdAt: ts.subtract(const Duration(days: 45)),
      ),
      MaternalProfile(
        id: 'pat_anitha_gowda',
        role: ChiguruUserRole.patient,
        fullName: 'Anitha Gowda (Day 1 Postpartum)',
        phoneNumber: '+91-94480-11203',
        weightKg: 58.0,
        ashaWorkerId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        gestationalWeek: 40,
        createdAt: ts.subtract(const Duration(days: 90)),
      ),
      MaternalProfile(
        id: 'pat_divya_shetty',
        role: ChiguruUserRole.patient,
        fullName: 'Divya Shetty (36w)',
        phoneNumber: '+91-94480-11204',
        weightKg: 67.0,
        ashaWorkerId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        gestationalWeek: 36,
        createdAt: ts.subtract(const Duration(days: 75)),
      ),
    ];
  }

  /// Seeds the 4 Malnad mothers and 7-day rolling vitals baselines when
  /// Supabase is unconfigured or offline.
  static Future<bool> seedIfOfflineOrUnconfigured({bool force = false}) async {
    if (!force && SupabaseService.isConfigured) {
      return false;
    }

    final now = DateTime.now().toUtc();
    final cohort = buildDemoCohort(now: now);

    try {
      await AshaCohortService.instance
          .cacheAssignedMothers(demoAshaWorkerId, cohort);
    } catch (e) {
      debugPrint('DemoCohortBootstrapper cohort cache note: $e');
    }

    // Default to ASHA Kavitha + Lakshmi Bai if no user is logged in yet.
    if (LocalAuthService.currentUserId == null || force) {
      await LocalAuthService.login(
        demoAshaWorkerId,
        role: ChiguruUserRole.ashaWorker,
        fullName: demoAshaWorkerName,
        district: 'Shivamogga · Thirthahalli PHC',
      );
    }
    if (LocalAuthService.effectivePatientId == null ||
        LocalAuthService.effectivePatientId == demoAshaWorkerId ||
        force) {
      await LocalAuthService.setActiveCohortPatient(cohort.first);
    }

    // Pre-load 7-day rolling vitals history for PersonalBaselineEngine + DigitalTwin.
    await _seed7DayVitals(now);

    // Pre-seed multi-week 4D Fetal & Womb longitudinal timelines for all 4 mothers.
    await _seed4dFetalTimelines(now);

    // Pre-load Divya Shetty's DIPSI GDM metabolic log.
    try {
      await MetabolicTrackerService.instance.logReading(
        patientId: 'pat_divya_shetty',
        fastingGlucoseMgDl: 98.0,
        postprandial1hMgDl: 156.0,
        postprandial2hMgDl: 134.0,
        tshMiuL: 2.3,
        ogtt75gFlag: true,
        dietaryAdherenceScore: 88,
      );
    } catch (e) {
      debugPrint('DemoCohortBootstrapper metabolic seed note: $e');
    }

    _seeded = true;
    return true;
  }

  static Future<void> _seed7DayVitals(DateTime now) async {
    final baselineEngine = PersonalBaselineEngine.instance;

    // 1. Lakshmi Bai (34w): Stealth Preeclampsia Drift (+18 mmHg jump to 128/84)
    final lakshmiSbp = [110.0, 110.0, 111.0, 110.0, 112.0, 122.0, 128.0];
    final lakshmiDbp = [70.0, 70.0, 71.0, 70.0, 72.0, 80.0, 84.0];
    for (int i = 0; i < 7; i++) {
      final daysAgo = 6 - i;
      final isLatest = i == 6;
      await baselineEngine.cacheReading(
        VitalsReading(
          id: 'demo_lakshmi_d$i',
          patientId: 'pat_lakshmi_bai',
          recordedByUserId: demoAshaWorkerId,
          gestationalWeek: 34,
          systolicBp: lakshmiSbp[i],
          diastolicBp: lakshmiDbp[i],
          heartRate: isLatest ? 96.0 : 80.0,
          spO2: isLatest ? 97.0 : 98.5,
          temperature: 36.8,
          respiratoryRate: isLatest ? 20.0 : 17.0,
          bloodGlucose: 94.0,
          hemoglobin: 11.2,
          bodyWeight: 64.0,
          fetalHeartRate: 146.0,
          urineProtein: isLatest ? 1 : 0,
          riskScore: isLatest ? 0.72 : 0.22,
          isAnomaly: isLatest,
          severity: isLatest ? RiskSeverity.high : RiskSeverity.low,
          source: 'demo_seed',
          recordedAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    // 2. Meena Kumari (28w): Severe Maternal Anemia (Hb 6.3 g/dL)
    for (int i = 0; i < 7; i++) {
      final daysAgo = 6 - i;
      final hb = 7.1 - (i * 0.13);
      await baselineEngine.cacheReading(
        VitalsReading(
          id: 'demo_meena_d$i',
          patientId: 'pat_meena_kumari',
          recordedByUserId: demoAshaWorkerId,
          gestationalWeek: 28,
          systolicBp: 108.0,
          diastolicBp: 68.0,
          heartRate: i == 6 ? 104.0 : 92.0,
          spO2: 97.0,
          temperature: 36.7,
          respiratoryRate: 19.0,
          bloodGlucose: 88.0,
          hemoglobin: i == 6 ? 6.3 : double.parse(hb.toStringAsFixed(1)),
          bodyWeight: 51.5,
          fetalHeartRate: 148.0,
          urineProtein: 0,
          riskScore: i == 6 ? 0.81 : 0.45,
          isAnomaly: i == 6,
          severity: i == 6 ? RiskSeverity.critical : RiskSeverity.moderate,
          source: 'demo_seed',
          recordedAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    // 3. Anitha Gowda (Day 1 Postpartum): Occult PPH Warning (Reserve 26/100, 620 mL)
    for (int i = 0; i < 7; i++) {
      final daysAgo = 6 - i;
      final isLatest = i == 6;
      await baselineEngine.cacheReading(
        VitalsReading(
          id: 'demo_anitha_d$i',
          patientId: 'pat_anitha_gowda',
          recordedByUserId: demoAshaWorkerId,
          gestationalWeek: 40,
          systolicBp: isLatest ? 98.0 : 114.0,
          diastolicBp: isLatest ? 64.0 : 74.0,
          heartRate: isLatest ? 118.0 : 82.0,
          spO2: isLatest ? 96.0 : 98.5,
          temperature: 37.0,
          respiratoryRate: isLatest ? 23.0 : 17.0,
          bloodGlucose: 92.0,
          hemoglobin: isLatest ? 8.6 : 10.4,
          bodyWeight: 58.0,
          fetalHeartRate: 0.0,
          urineProtein: 0,
          riskScore: isLatest ? 0.86 : 0.25,
          isAnomaly: isLatest,
          severity: isLatest ? RiskSeverity.critical : RiskSeverity.low,
          source: 'demo_seed',
          recordedAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    // 4. Divya Shetty (36w): Reactive Baseline & DIPSI GDM Control
    for (int i = 0; i < 7; i++) {
      final daysAgo = 6 - i;
      await baselineEngine.cacheReading(
        VitalsReading(
          id: 'demo_divya_d$i',
          patientId: 'pat_divya_shetty',
          recordedByUserId: demoAshaWorkerId,
          gestationalWeek: 36,
          systolicBp: 114.0,
          diastolicBp: 74.0,
          heartRate: 82.0,
          spO2: 99.0,
          temperature: 36.7,
          respiratoryRate: 16.0,
          bloodGlucose: 134.0,
          hemoglobin: 11.8,
          bodyWeight: 67.0,
          fetalHeartRate: 142.0,
          urineProtein: 0,
          riskScore: 0.18,
          isAnomaly: false,
          severity: RiskSeverity.low,
          source: 'demo_seed',
          recordedAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }
  }

  static Future<void> _seed4dFetalTimelines(DateTime now) async {
    final engine = FetalWombTwinEngine.instance;
    final configs = <({String id, int ga})>[
      (id: 'pat_lakshmi_bai', ga: 34),
      (id: 'pat_meena_kumari', ga: 28),
      (id: 'pat_anitha_gowda', ga: 40),
      (id: 'pat_divya_shetty', ga: 36),
    ];
    for (final cfg in configs) {
      await engine.reconstructTimelineForPatient(
        patientId: cfg.id,
        currentGestationalWeeks: cfg.ga,
      );
    }
  }
}
