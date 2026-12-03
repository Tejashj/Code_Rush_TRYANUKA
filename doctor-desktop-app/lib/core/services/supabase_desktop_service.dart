import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/digital_twin_inspector/models/hr_anomaly_alert.dart';
import '../config/env_config.dart';

enum CloudSyncMode {
  liveConnected,
  demoFallback,
}

/// Unified Supabase PostgreSQL + Realtime client for the Doctor Desktop Command Center.
///
/// Queries `profiles`, `asha_assignments`, `vitals_logs`, `epds_assessments`,
/// `subjective_checkins`, `prescriptions`, `appointments`, and `medmesh_alerts`
/// using [ChiguruSchema], and falls back gracefully to seeded demo data if
/// offline or if tables are not yet provisioned.
class SupabaseDesktopService {
  SupabaseClient? _client;
  RealtimeChannel? _realtimeChannel;
  bool _initialized = false;
  CloudSyncMode _mode = CloudSyncMode.demoFallback;
  String? _lastError;

  final _alertInsertController = StreamController<MedMeshEmergencyPacket>.broadcast();
  final _vitalsInsertController = StreamController<VitalsReading>.broadcast();
  final _twinForecastController = StreamController<DigitalTwinForecast>.broadcast();
  final _voiceTriageController = StreamController<VoiceTriageResult>.broadcast();
  final _hrAnomalyController = StreamController<HrAnomalyAlert>.broadcast();
  final _anemiaController = StreamController<AnemiaScreeningResult>.broadcast();
  final _cameraPpgController = StreamController<CameraPpgReading>.broadcast();
  final _nstController = StreamController<DopplerNstResult>.broadcast();
  final _kickContractionController = StreamController<FetalKickContractionLog>.broadcast();
  final _pphShockController = StreamController<PphShockAssessment>.broadcast();
  final _pttController = StreamController<CufflessPttReading>.broadcast();
  final _bloodLossController = StreamController<BloodLossGravimetricLog>.broadcast();
  final _postnatalVisionController =
      StreamController<PostnatalVisionScreening>.broadcast();
  final _ambulanceDispatchController =
      StreamController<AmbulanceDispatchPlan>.broadcast();
  final _facilityReadinessController =
      StreamController<FacilityReadinessSnapshot>.broadcast();
  final _metabolicController = StreamController<MetabolicGlycemicLog>.broadcast();
  final _ashaVisitController = StreamController<AshaFieldVisitLog>.broadcast();
  final _syncModeController = StreamController<CloudSyncMode>.broadcast();
  final _realtimeChangeController = StreamController<String>.broadcast();

  CloudSyncMode get mode => _mode;
  bool get isLiveConnected => _mode == CloudSyncMode.liveConnected;
  String? get lastError => _lastError;
  SupabaseClient? get client => _client;

  Stream<MedMeshEmergencyPacket> get liveMedmeshAlertsStream =>
      _alertInsertController.stream;
  Stream<VitalsReading> get liveVitalsStream => _vitalsInsertController.stream;
  Stream<DigitalTwinForecast> get liveDigitalTwinForecastsStream =>
      _twinForecastController.stream;
  Stream<VoiceTriageResult> get liveVoiceTriageStream =>
      _voiceTriageController.stream;
  Stream<HrAnomalyAlert> get liveHrAnomalyAlertsStream =>
      _hrAnomalyController.stream;
  Stream<AnemiaScreeningResult> get liveAnemiaScreeningsStream =>
      _anemiaController.stream;
  Stream<CameraPpgReading> get liveCameraPpgStream =>
      _cameraPpgController.stream;
  Stream<DopplerNstResult> get liveDopplerNstStream => _nstController.stream;
  Stream<FetalKickContractionLog> get liveKickContractionStream =>
      _kickContractionController.stream;
  Stream<PphShockAssessment> get livePphShockStream => _pphShockController.stream;
  Stream<CufflessPttReading> get liveCufflessPttStream => _pttController.stream;
  Stream<BloodLossGravimetricLog> get liveBloodLossStream =>
      _bloodLossController.stream;
  Stream<PostnatalVisionScreening> get livePostnatalVisionStream =>
      _postnatalVisionController.stream;
  Stream<AmbulanceDispatchPlan> get liveAmbulanceDispatchesStream =>
      _ambulanceDispatchController.stream;
  Stream<FacilityReadinessSnapshot> get liveFacilityReadinessStream =>
      _facilityReadinessController.stream;
  Stream<MetabolicGlycemicLog> get liveMetabolicLogsStream =>
      _metabolicController.stream;
  Stream<AshaFieldVisitLog> get liveAshaFieldVisitsStream =>
      _ashaVisitController.stream;
  Stream<CloudSyncMode> get syncModeStream => _syncModeController.stream;
  Stream<String> get realtimeTableChanges => _realtimeChangeController.stream;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    if (!EnvConfig.hasSupabaseConfig) {
      _setMode(CloudSyncMode.demoFallback, error: 'Supabase credentials not set in .env');
      return;
    }

    try {
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        publishableKey: EnvConfig.supabaseAnonKey,
      );
      _client = Supabase.instance.client;
      await _verifyConnectivityAndSubscribe();
    } catch (e) {
      debugPrint('Supabase initialization fallback to demo mode: $e');
      _setMode(CloudSyncMode.demoFallback, error: e.toString());
    }
  }

  Future<void> _verifyConnectivityAndSubscribe() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(ChiguruSchema.profilesTable).select('id').limit(1);
      _setMode(CloudSyncMode.liveConnected);
      _subscribeRealtime(client);
    } catch (e) {
      debugPrint('Supabase connectivity check failed, using demo fallback: $e');
      _setMode(CloudSyncMode.demoFallback, error: e.toString());
    }
  }

  void _subscribeRealtime(SupabaseClient client) {
    _realtimeChannel?.unsubscribe();
    final channel = client.channel('chiguru-doctor-command-center');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.medmeshAlertsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.medmeshAlertsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _alertInsertController.add(MedMeshEmergencyPacket.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: ChiguruSchema.vitalsLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.vitalsLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _vitalsInsertController.add(VitalsReading.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.epdsAssessmentsTable,
          callback: (_) => _realtimeChangeController.add(ChiguruSchema.epdsAssessmentsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.subjectiveCheckinsTable,
          callback: (_) => _realtimeChangeController.add(ChiguruSchema.subjectiveCheckinsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.prescriptionsTable,
          callback: (_) => _realtimeChangeController.add(ChiguruSchema.prescriptionsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.appointmentsTable,
          callback: (_) => _realtimeChangeController.add(ChiguruSchema.appointmentsTable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.digitalTwinForecastsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.digitalTwinForecastsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _twinForecastController.add(DigitalTwinForecast.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: ChiguruSchema.voiceTriageLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.voiceTriageLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _voiceTriageController.add(VoiceTriageResult.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'hr_anomaly_alerts',
          callback: (payload) {
            _realtimeChangeController.add('hr_anomaly_alerts');
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _hrAnomalyController.add(HrAnomalyAlert.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.anemiaScreeningsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.anemiaScreeningsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _anemiaController.add(AnemiaScreeningResult.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.fetalWombTwinsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.fetalWombTwinsTable);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: ChiguruSchema.cameraPpgLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.cameraPpgLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _cameraPpgController.add(CameraPpgReading.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.dopplerNstStripsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.dopplerNstStripsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _nstController.add(DopplerNstResult.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.kickContractionLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.kickContractionLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _kickContractionController.add(FetalKickContractionLog.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.pphShockAssessmentsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.pphShockAssessmentsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _pphShockController.add(PphShockAssessment.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: ChiguruSchema.cufflessPttLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.cufflessPttLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _pttController.add(CufflessPttReading.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.bloodLossLogsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.bloodLossLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _bloodLossController.add(BloodLossGravimetricLog.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.postnatalVisionScreeningsTable,
          callback: (payload) {
            _realtimeChangeController
                .add(ChiguruSchema.postnatalVisionScreeningsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _postnatalVisionController
                    .add(PostnatalVisionScreening.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.ambulanceDispatchesTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.ambulanceDispatchesTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _ambulanceDispatchController
                    .add(AmbulanceDispatchPlan.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.facilityReadinessTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.facilityReadinessTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _facilityReadinessController
                    .add(FacilityReadinessSnapshot.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.metabolicGlycemicLogsTable,
          callback: (payload) {
            _realtimeChangeController
                .add(ChiguruSchema.metabolicGlycemicLogsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _metabolicController.add(MetabolicGlycemicLog.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: ChiguruSchema.ashaFieldVisitsTable,
          callback: (payload) {
            _realtimeChangeController.add(ChiguruSchema.ashaFieldVisitsTable);
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              try {
                _ashaVisitController.add(AshaFieldVisitLog.fromJson(record));
              } catch (_) {}
            }
          },
        )
        .subscribe();

    _realtimeChannel = channel;
  }

  Future<List<MaternalProfile>> fetchProfiles({ChiguruUserRole? role}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final query = client.from(ChiguruSchema.profilesTable).select();
      final rows = role != null
          ? await query.eq('role', role.dbValue)
          : await query;
      return List<Map<String, dynamic>>.from(rows)
          .map(MaternalProfile.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchProfiles error: $e');
      return const [];
    }
  }

  Future<List<AshaAssignment>> fetchAshaAssignments() async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client.from(ChiguruSchema.ashaAssignmentsTable).select();
      return List<Map<String, dynamic>>.from(rows)
          .map(AshaAssignment.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchAshaAssignments error: $e');
      return const [];
    }
  }

  Future<List<MedMeshEmergencyPacket>> fetchMedmeshAlerts({int limit = 100}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.medmeshAlertsTable)
          .select()
          .order('recorded_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(MedMeshEmergencyPacket.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchMedmeshAlerts error: $e');
      return const [];
    }
  }

  Future<List<VitalsReading>> fetchVitalsLogs({String? patientId, int limit = 200}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.vitalsLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(VitalsReading.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchVitalsLogs error: $e');
      return const [];
    }
  }

  Future<List<EpdsRecord>> fetchEpdsAssessments({required String patientId}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.epdsAssessmentsTable)
          .select()
          .eq('patient_id', patientId)
          .order('recorded_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows).map(EpdsRecord.fromJson).toList();
    } catch (e) {
      debugPrint('fetchEpdsAssessments error: $e');
      return const [];
    }
  }

  Future<List<SubjectiveCheckin>> fetchSubjectiveCheckins({
    required String patientId,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.subjectiveCheckinsTable)
          .select()
          .eq('patient_id', patientId)
          .order('recorded_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows)
          .map(SubjectiveCheckin.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchSubjectiveCheckins error: $e');
      return const [];
    }
  }

  Future<List<PrescriptionAlert>> fetchPrescriptionAlerts({
    required String patientId,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.prescriptionsTable)
          .select()
          .eq('patient_id', patientId)
          .order('analyzed_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows)
          .map(PrescriptionAlert.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchPrescriptionAlerts error: $e');
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchAppointments({String? patientId}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.appointmentsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('date', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      debugPrint('fetchAppointments error: $e');
      return const [];
    }
  }

  Future<bool> acknowledgeMedmeshAlert({
    required String alertId,
    required String doctorId,
  }) async {
    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection('dispatch_acks').doc(alertId).set(
          <String, dynamic>{
            'alert_id': alertId,
            'acknowledged': true,
            'acknowledged_by_doctor_id': doctorId,
            'updated_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      } catch (e) {
        debugPrint('Firestore dispatch_acks ack skipped: $e');
      }
    }
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client
          .from(ChiguruSchema.medmeshAlertsTable)
          .update({'acknowledged': true})
          .eq('alert_id', alertId);
      return true;
    } catch (e) {
      debugPrint('acknowledgeMedmeshAlert fallback: $e');
      return false;
    }
  }

  Future<bool> assignDoctorToAlert({
    required String patientId,
    required String doctorId,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client
          .from(ChiguruSchema.profilesTable)
          .update({'consulting_doctor_id': doctorId})
          .eq('id', patientId);
      return true;
    } catch (e) {
      debugPrint('assignDoctorToAlert fallback: $e');
      return false;
    }
  }

  Future<List<DigitalTwinForecast>> fetchDigitalTwinForecasts({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.digitalTwinForecastsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('computed_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(DigitalTwinForecast.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchDigitalTwinForecasts error: $e');
      return const [];
    }
  }

  Future<List<VoiceTriageResult>> fetchVoiceTriageLogs({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.voiceTriageLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(VoiceTriageResult.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchVoiceTriageLogs error: $e');
      return const [];
    }
  }

  Future<List<HrAnomalyAlert>> fetchHrAnomalyAlerts({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from('hr_anomaly_alerts').select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(HrAnomalyAlert.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchHrAnomalyAlerts error: $e');
      return const [];
    }
  }

  Future<bool> acknowledgeHrAnomalyAlert({
    required String alertId,
    required String doctorId,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client.from('hr_anomaly_alerts').update({
        'acknowledged': true,
        'acknowledged_by_doctor_id': doctorId,
        'acknowledged_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', alertId);
      _realtimeChangeController.add('hr_anomaly_alerts');
      return true;
    } catch (e) {
      debugPrint('acknowledgeHrAnomalyAlert error: $e');
      return false;
    }
  }

  Future<bool> dispatchDoctorSbarAction({
    required String patientId,
    required String doctorId,
    required String doctorName,
    required String sbarSummary,
    required String instructions,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client.from(ChiguruSchema.medmeshAlertsTable).upsert({
        'alert_id': 'sbar-$patientId-${DateTime.now().millisecondsSinceEpoch}',
        'patient_id': patientId,
        'recorded_by_user_id': doctorId,
        'device_id': 'phc-command-desk',
        'alert_type': 'DOCTOR_SBAR_INSTRUCTION',
        'risk_score': 50.0,
        'severity': RiskSeverity.high.name,
        'priority_tier': 'P1',
        'notes': '$doctorName: $instructions\n[$sbarSummary]',
        'acknowledged': true,
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('dispatchDoctorSbarAction fallback: $e');
      return false;
    }
  }

  Future<List<AnemiaScreeningResult>> fetchAnemiaScreenings({
    String? patientId,
    int limit = 60,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.anemiaScreeningsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('scanned_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(AnemiaScreeningResult.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchAnemiaScreenings error: $e');
      return const [];
    }
  }

  Future<List<CameraPpgReading>> fetchCameraPpgLogs({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.cameraPpgLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(CameraPpgReading.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchCameraPpgLogs error: $e');
      return const [];
    }
  }

  Future<bool> logAnemiaReferralOrder({
    required String screeningId,
    required String patientId,
    required String doctorId,
    required String doctorName,
    required String orderType,
    required String notes,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client.from(ChiguruSchema.medmeshAlertsTable).upsert({
        'alert_id': 'anemia-$screeningId-${DateTime.now().millisecondsSinceEpoch}',
        'patient_id': patientId,
        'recorded_by_user_id': doctorId,
        'device_id': 'phc-command-desk',
        'alert_type': orderType,
        'risk_score': orderType.contains('IRON_SUCROSE') ? 85.0 : 55.0,
        'severity': orderType.contains('IRON_SUCROSE')
            ? RiskSeverity.critical.name
            : RiskSeverity.high.name,
        'priority_tier': orderType.contains('IRON_SUCROSE') ? 'P0' : 'P1',
        'notes': '$doctorName: $notes',
        'acknowledged': true,
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('logAnemiaReferralOrder fallback: $e');
      return false;
    }
  }

  Future<bool> promoteCameraPpgToVitals({
    required CameraPpgReading reading,
    required double gestationalWeek,
    required String doctorId,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      final score = (reading.estimatedSystolicBp >= 140 || reading.estimatedSpo2 < 94)
          ? 62.0
          : 20.0;
      await client.from(ChiguruSchema.vitalsLogsTable).insert({
        'id': 'vit-ppg-${reading.id}-${DateTime.now().millisecondsSinceEpoch}',
        'patient_id': reading.patientId,
        'recorded_by_user_id': doctorId,
        'gestational_week': gestationalWeek,
        'systolic_bp': reading.estimatedSystolicBp,
        'diastolic_bp': reading.estimatedDiastolicBp,
        'heart_rate': reading.heartRateBpm,
        'spo2': reading.estimatedSpo2,
        'temperature': 36.8,
        'respiratory_rate': 18.0,
        'blood_glucose': 95.0,
        'hemoglobin': 11.0,
        'body_weight': 60.0,
        'fetal_heart_rate': 140.0,
        'urine_protein': 0.0,
        'risk_score': score,
        'raw_mse': 0.015,
        'is_anomaly': score >= 50.0,
        'severity': RiskSeverity.fromScore(score).name,
        'source': 'camera_ppg_verified',
        'recorded_at': reading.recordedAt.toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('promoteCameraPpgToVitals fallback: $e');
      return false;
    }
  }

  Future<List<DopplerNstResult>> fetchDopplerNstStrips({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.dopplerNstStripsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(DopplerNstResult.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchDopplerNstStrips error: $e');
      return const [];
    }
  }

  Future<List<FetalKickContractionLog>> fetchKickContractionLogs({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.kickContractionLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('session_start', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(FetalKickContractionLog.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchKickContractionLogs error: $e');
      return const [];
    }
  }

  Future<bool> dispatchUrgentFetalOrder({
    required String orderCode,
    required String patientId,
    required String doctorId,
    required String doctorName,
    required String notes,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client.from(ChiguruSchema.medmeshAlertsTable).upsert({
        'alert_id': '$orderCode-$patientId-${DateTime.now().millisecondsSinceEpoch}',
        'patient_id': patientId,
        'recorded_by_user_id': doctorId,
        'device_id': 'phc-command-desk',
        'alert_type': orderCode,
        'risk_score': 90.0,
        'severity': RiskSeverity.critical.name,
        'priority_tier': 'P0',
        'notes': '$doctorName: $notes',
        'acknowledged': true,
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('dispatchUrgentFetalOrder fallback: $e');
      return false;
    }
  }

  Future<List<PphShockAssessment>> fetchPphShockAssessments({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.pphShockAssessmentsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('assessed_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(PphShockAssessment.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchPphShockAssessments error: $e');
      return const [];
    }
  }

  Future<List<CufflessPttReading>> fetchCufflessPttLogs({
    String? patientId,
    int limit = 60,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.cufflessPttLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: true).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(CufflessPttReading.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchCufflessPttLogs error: $e');
      return const [];
    }
  }

  Future<List<BloodLossGravimetricLog>> fetchBloodLossLogs({
    String? patientId,
    int limit = 40,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.bloodLossLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('captured_at', ascending: true).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(BloodLossGravimetricLog.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchBloodLossLogs error: $e');
      return const [];
    }
  }

  Future<List<PostnatalVisionScreening>> fetchPostnatalVisionScreenings({
    String? patientId,
    int limit = 40,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query =
          client.from(ChiguruSchema.postnatalVisionScreeningsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('scanned_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(PostnatalVisionScreening.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchPostnatalVisionScreenings error: $e');
      return const [];
    }
  }

  Future<List<AmbulanceDispatchPlan>> fetchAmbulanceDispatches({
    String? patientId,
    int limit = 40,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.ambulanceDispatchesTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('created_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(AmbulanceDispatchPlan.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchAmbulanceDispatches error: $e');
      return const [];
    }
  }

  Future<List<FacilityReadinessSnapshot>> fetchFacilityReadiness() async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client.from(ChiguruSchema.facilityReadinessTable).select();
      return List<Map<String, dynamic>>.from(rows)
          .map(FacilityReadinessSnapshot.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchFacilityReadiness error: $e');
      return const [];
    }
  }

  Future<bool> dispatchAmbulancePlan(AmbulanceDispatchPlan plan) async {
    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection('dispatch_acks').doc(plan.id).set(
          <String, dynamic>{
            ...plan.toJson(),
            'updated_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      } catch (e) {
        debugPrint('Firestore dispatch_acks plan skipped: $e');
      }
    }
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client
          .from(ChiguruSchema.ambulanceDispatchesTable)
          .upsert(plan.toJson());
      return true;
    } catch (e) {
      debugPrint('dispatchAmbulancePlan fallback: $e');
      return false;
    }
  }

  Future<List<MetabolicGlycemicLog>> fetchMetabolicGlycemicLogs({
    String? patientId,
    int limit = 40,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.metabolicGlycemicLogsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query.order('recorded_at', ascending: true).limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(MetabolicGlycemicLog.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchMetabolicGlycemicLogs error: $e');
      return const [];
    }
  }

  Future<List<AshaFieldVisitLog>> fetchAshaFieldVisits({int limit = 60}) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.ashaFieldVisitsTable)
          .select()
          .order('visited_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(AshaFieldVisitLog.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchAshaFieldVisits error: $e');
      return const [];
    }
  }

  Future<bool> issueMetabolicProtocol({
    required String patientId,
    required String doctorId,
    required String doctorName,
    required String protocolNotes,
  }) async {
    return dispatchUrgentFetalOrder(
      orderCode: 'DIPSI_MNT_METFORMIN_INSULIN_PROTOCOL',
      patientId: patientId,
      doctorId: doctorId,
      doctorName: doctorName,
      notes: protocolNotes,
    );
  }

  Future<bool> logClinicalReferralPacket(ClinicalReferralPacket packet) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return false;
    try {
      await client
          .from(ChiguruSchema.clinicalReferralPacketsTable)
          .upsert(packet.toJson());
      return true;
    } catch (e) {
      debugPrint('logClinicalReferralPacket fallback: $e');
      return false;
    }
  }

  Future<List<FetalWombTwinSnapshot>> fetchFetalWombTwinSnapshots({
    String? patientId,
    int limit = 30,
  }) async {
    final client = _client;
    if (client == null || _mode != CloudSyncMode.liveConnected) return const [];
    try {
      var query = client.from(ChiguruSchema.fetalWombTwinsTable).select();
      if (patientId != null) {
        query = query.eq('patient_id', patientId);
      }
      final rows = await query
          .order('gestational_weeks', ascending: true)
          .order('recorded_at', ascending: true)
          .limit(limit);
      return List<Map<String, dynamic>>.from(rows)
          .map(FetalWombTwinSnapshot.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchFetalWombTwinSnapshots error: $e');
      return const [];
    }
  }

  Future<void> reconnect() async {
    await _verifyConnectivityAndSubscribe();
  }

  void _setMode(CloudSyncMode next, {String? error}) {
    _mode = next;
    _lastError = error;
    if (!_syncModeController.isClosed) {
      _syncModeController.add(next);
    }
  }

  void dispose() {
    _realtimeChannel?.unsubscribe();
    _alertInsertController.close();
    _vitalsInsertController.close();
    _twinForecastController.close();
    _voiceTriageController.close();
    _hrAnomalyController.close();
    _anemiaController.close();
    _cameraPpgController.close();
    _nstController.close();
    _kickContractionController.close();
    _pphShockController.close();
    _pttController.close();
    _bloodLossController.close();
    _postnatalVisionController.close();
    _ambulanceDispatchController.close();
    _facilityReadinessController.close();
    _metabolicController.close();
    _ashaVisitController.close();
    _syncModeController.close();
    _realtimeChangeController.close();
  }
}
