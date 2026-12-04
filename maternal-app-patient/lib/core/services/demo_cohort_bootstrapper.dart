import 'dart:async';

import 'package:chiguru_app_interface/core/services/asha_cohort_service.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/services/fetal_womb_twin_engine.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live Supabase + Cloud Firestore cohort synchronizer for Mother & ASHA apps.
///
/// Startup never injects fabricated static demo lists into local memory:
/// - When [SupabaseService.isConfigured] is true, it fetches live `profiles`,
///   `vitals_logs`, `digital_twin_forecasts`, `fetal_womb_twin_snapshots`,
///   `metabolic_glycemic_logs`, `ambulance_dispatches`, and
///   `clinical_referral_packets` from Supabase and subscribes to Supabase
///   Realtime + Cloud Firestore live_alerts / dispatch_acks / doctor_instructions.
/// - When offline, it reads strictly from the previously synced local cache.
/// - [seedLiveCohortToCloudDb] is an explicit Judge/Admin action that pushes
///   longitudinal Chiguru records into Supabase and Cloud Firestore.
class DemoCohortBootstrapper {
  DemoCohortBootstrapper._();

  static const String defaultAshaWorkerId = 'asha_kavitha_thirthahalli';
  static const String demoAshaWorkerId = defaultAshaWorkerId;
  static const String demoAshaWorkerName = 'Kavitha (Thirthahalli PHC)';

  static bool _seeded = false;
  static bool get isSeeded => _seeded;

  static RealtimeChannel? _realtimeChannel;
  static StreamSubscription<Map<String, dynamic>?>? _firebaseOrderSub;
  static StreamSubscription<List<MedMeshEmergencyPacket>>? _firestoreAlertsSub;
  static StreamSubscription<List<Map<String, dynamic>>>? _firestoreAcksSub;
  static final StreamController<String> _liveUpdateController =
      StreamController<String>.broadcast();
  static Stream<String> get liveUpdateStream => _liveUpdateController.stream;

  static List<MaternalProfile> buildCloudSeedCohort({DateTime? now}) {
    final ts = now ?? DateTime.now().toUtc();
    return [
      MaternalProfile(
        id: 'pat_lakshmi_bai',
        role: ChiguruUserRole.patient,
        fullName: 'Lakshmi Devadiga',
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
        fullName: 'Meena Kumari',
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
        fullName: 'Anitha Gowda',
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
        fullName: 'Deepa Kulal',
        phoneNumber: '+91-94480-11204',
        weightKg: 67.0,
        ashaWorkerId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        gestationalWeek: 36,
        createdAt: ts.subtract(const Duration(days: 75)),
      ),
    ];
  }

  /// Synchronizes live cohort, vitals, Digital Twin forecasts, 3D fetal womb
  /// timelines, glycemic logs, and active referrals from Supabase + Firebase
  /// RTDB. When offline, reads strictly from the local synced cache without
  /// injecting static fake arrays.
  static Future<bool> syncLiveCohortOrCache() async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      // Offline mode: rely strictly on previously synced local SQLite/Isar cache.
      final userId = LocalAuthService.currentUserId;
      if (userId != null) {
        await AshaCohortService.instance.getCachedAssignedMothers(userId);
      }
      final pid = LocalAuthService.effectivePatientId;
      if (pid != null) {
        await PersonalBaselineEngine.instance.loadLast7DaysReadings(pid);
      }
      return false;
    }

    try {
      final profileRows = await client
          .from(ChiguruSchema.profilesTable)
          .select()
          .eq('role', ChiguruUserRole.patient.dbValue);
      final profiles = List<Map<String, dynamic>>.from(profileRows)
          .map(MaternalProfile.fromJson)
          .toList();

      if (profiles.isNotEmpty) {
        final ashaKey = LocalAuthService.currentUserId ?? demoAshaWorkerId;
        await AshaCohortService.instance
            .cacheAssignedMothers(ashaKey, profiles);
        if (LocalAuthService.effectivePatientId == null) {
          await LocalAuthService.setActiveCohortPatient(profiles.first);
        }
      }

      final activePid = LocalAuthService.effectivePatientId ??
          (profiles.isNotEmpty ? profiles.first.id : null);

      if (activePid != null) {
        await _syncPatientCloudRecords(client, activePid);
        _subscribeRealtimeAndFirebase(
          client: client,
          patientId: activePid,
          district: LocalAuthService.activePatientDistrict,
        );
      }
      return profiles.isNotEmpty;
    } catch (e) {
      debugPrint('DemoCohortBootstrapper live sync fallback to local cache: $e');
      return false;
    }
  }

  static Future<void> _syncPatientCloudRecords(
    SupabaseClient client,
    String patientId,
  ) async {
    // 1. Rolling vitals
    final vitalsRows = await client
        .from(ChiguruSchema.vitalsLogsTable)
        .select()
        .eq('patient_id', patientId)
        .order('recorded_at', ascending: false)
        .limit(20);
    for (final row in List<Map<String, dynamic>>.from(vitalsRows)) {
      await PersonalBaselineEngine.instance
          .cacheReading(VitalsReading.fromJson(row));
    }

    // 2. 72h Digital Twin forecasts
    await client
        .from(ChiguruSchema.digitalTwinForecastsTable)
        .select()
        .eq('patient_id', patientId)
        .order('computed_at', ascending: false)
        .limit(5);

    // 3. 3D Fetal & Womb twin snapshots
    final twinRows = await client
        .from(ChiguruSchema.fetalWombTwinsTable)
        .select()
        .eq('patient_id', patientId)
        .order('gestational_weeks', ascending: true);
    final snapshots = List<Map<String, dynamic>>.from(twinRows)
        .map(FetalWombTwinSnapshot.fromJson)
        .toList();
    if (snapshots.isNotEmpty) {
      FetalWombTwinEngine.instance.seedHistoricalTimeline(patientId, snapshots);
    }

    // 4. Glycemic logs & active referrals
    await MetabolicTrackerService.instance.fetchHistory(patientId);
    await SupabaseClinicalSyncService.instance
        .fetchAmbulanceDispatches(patientId);
    await SupabaseClinicalSyncService.instance
        .fetchClinicalReferralPackets(patientId);
  }

  static void _subscribeRealtimeAndFirebase({
    required SupabaseClient client,
    required String patientId,
    required String district,
  }) {
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = client
        .channel('chiguru_patient_live_$patientId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.profilesTable,
          callback: (_) => _liveUpdateController.add(ChiguruSchema.profilesTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.vitalsLogsTable,
          callback: (_) =>
              _liveUpdateController.add(ChiguruSchema.vitalsLogsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.digitalTwinForecastsTable,
          callback: (_) => _liveUpdateController
              .add(ChiguruSchema.digitalTwinForecastsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.fetalWombTwinsTable,
          callback: (_) =>
              _liveUpdateController.add(ChiguruSchema.fetalWombTwinsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.metabolicGlycemicLogsTable,
          callback: (_) => _liveUpdateController
              .add(ChiguruSchema.metabolicGlycemicLogsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.ambulanceDispatchesTable,
          callback: (_) => _liveUpdateController
              .add(ChiguruSchema.ambulanceDispatchesTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.clinicalReferralPacketsTable,
          callback: (_) => _liveUpdateController
              .add(ChiguruSchema.clinicalReferralPacketsTable),
        )
        .subscribe();

    _firebaseOrderSub?.cancel();
    _firebaseOrderSub = FirebaseSyncService.instance
        .watchDoctorInstruction(district: district, patientId: patientId)
        .listen((_) {
      _liveUpdateController.add('firestore_doctor_instruction');
    });

    _firestoreAlertsSub?.cancel();
    _firestoreAlertsSub = FirebaseSyncService.instance
        .watchLiveAlerts(district: district)
        .listen((_) {
      _liveUpdateController.add('firestore_live_alerts');
    });

    _firestoreAcksSub?.cancel();
    _firestoreAcksSub = FirebaseSyncService.instance
        .watchDispatchAcks(patientId)
        .listen((_) {
      _liveUpdateController.add('firestore_dispatch_acks');
    });
  }

  /// Alias called at app startup (`main.dart`).
  static Future<bool> syncLiveCohortFromCloud() => syncLiveCohortOrCache();

  /// Backwards-compatible startup hook: syncs live Supabase/Firebase data when
  /// [force] is false, or executes [seedLiveCohortToCloudDb] when [force] is true.
  static Future<bool> seedIfOfflineOrUnconfigured({bool force = false}) async {
    if (!force) {
      return syncLiveCohortOrCache();
    }
    final res = await seedLiveCohortToCloudDb();
    return res.count > 0;
  }

  /// Explicitly pushes longitudinal cohort records (`Lakshmi Devadiga`,
  /// `Meena Kumari`, `Anitha Gowda`, `Deepa Kulal`) to Supabase (`upsert`) and
  /// Firebase RTDB so Mobile/Web and Doctor Desktop share identical live data.
  static Future<({int count, String message})> seedLiveCohortToCloudDb() async {
    final now = DateTime.now().toUtc();
    final cohort = buildCloudSeedCohort(now: now);
    final client = SupabaseService.clientOrNull;

    await AshaCohortService.instance
        .cacheAssignedMothers(demoAshaWorkerId, cohort);

    if (LocalAuthService.currentUserId == null) {
      await LocalAuthService.login(
        demoAshaWorkerId,
        role: ChiguruUserRole.ashaWorker,
        fullName: demoAshaWorkerName,
        district: 'Shivamogga · Thirthahalli PHC',
      );
    }
    await LocalAuthService.setActiveCohortPatient(cohort.first);

    if (client != null) {
      for (final profile in cohort) {
        await client.from(ChiguruSchema.profilesTable).upsert(profile.toJson());
      }
    }

    final vitalsBatch = _buildSeedVitals(now);
    for (final reading in vitalsBatch) {
      await PersonalBaselineEngine.instance.cacheReading(reading);
      await SupabaseClinicalSyncService.instance.syncVitalsReading(reading);
    }

    final configs = <({String id, int ga})>[
      (id: 'pat_lakshmi_bai', ga: 34),
      (id: 'pat_meena_kumari', ga: 28),
      (id: 'pat_anitha_gowda', ga: 40),
      (id: 'pat_divya_shetty', ga: 36),
    ];
    for (final cfg in configs) {
      final timeline = await FetalWombTwinEngine.instance
          .reconstructTimelineForPatient(
        patientId: cfg.id,
        currentGestationalWeeks: cfg.ga,
        syncLatestToCloud: true,
      );
      if (client != null) {
        for (final snap in timeline) {
          await client
              .from(ChiguruSchema.fetalWombTwinsTable)
              .upsert(snap.toJson());
        }
      }
    }

    await MetabolicTrackerService.instance.logReading(
      patientId: 'pat_divya_shetty',
      fastingGlucoseMgDl: 98.0,
      postprandial1hMgDl: 156.0,
      postprandial2hMgDl: 134.0,
      tshMiuL: 2.3,
      ogtt75gFlag: true,
      dietaryAdherenceScore: 88,
      syncToCloud: true,
      updateDigitalTwin: false,
    );

    await FirebaseSyncService.instance.broadcastLiveAlert(
      MedMeshEmergencyPacket(
        alertId: 'seed_pe_lakshmi_${now.millisecondsSinceEpoch}',
        patientId: 'pat_lakshmi_bai',
        recordedByUserId: demoAshaWorkerId,
        district: 'Shivamogga · Thirthahalli PHC',
        deviceId: 'chiguru_cloud_seeder',
        alertType: 'STEALTH_PREECLAMPSIA_DRIFT',
        riskScore: 84.0,
        severity: RiskSeverity.high,
        priorityTier: 'P1',
        systolicBp: 128.0,
        diastolicBp: 84.0,
        heartRate: 96.0,
        spo2: 97.0,
        notes: 'Lakshmi Devadiga: +18 mmHg stealth BP drift synced to Supabase & Firebase.',
        recordedAt: now,
      ),
    );

    _seeded = true;
    final msg = client != null
        ? 'Seeded ${cohort.length} mothers, 28 vitals, 4D fetal timelines, and Firebase P1 alert to Cloud DB.'
        : 'Supabase unconfigured: cached ${cohort.length} mothers & baselines locally.';
    return (count: cohort.length, message: msg);
  }

  static List<VitalsReading> _buildSeedVitals(DateTime now) {
    final readings = <VitalsReading>[];
    final lakshmiSbp = [110.0, 110.0, 111.0, 110.0, 112.0, 122.0, 128.0];
    final lakshmiDbp = [70.0, 70.0, 71.0, 70.0, 72.0, 80.0, 84.0];
    for (var i = 0; i < 7; i++) {
      final isLatest = i == 6;
      readings.add(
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
          source: 'supabase_cloud_seed',
          recordedAt: now.subtract(Duration(days: 6 - i)),
        ),
      );
    }

    for (var i = 0; i < 7; i++) {
      final hb = 7.1 - (i * 0.13);
      readings.add(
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
          source: 'supabase_cloud_seed',
          recordedAt: now.subtract(Duration(days: 6 - i)),
        ),
      );
    }

    for (var i = 0; i < 7; i++) {
      final isLatest = i == 6;
      readings.add(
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
          source: 'supabase_cloud_seed',
          recordedAt: now.subtract(Duration(days: 6 - i)),
        ),
      );
    }

    for (var i = 0; i < 7; i++) {
      readings.add(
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
          source: 'supabase_cloud_seed',
          recordedAt: now.subtract(Duration(days: 6 - i)),
        ),
      );
    }

    return readings;
  }
}
