import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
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
        'alert_id': 'sbar-${patientId}-${DateTime.now().millisecondsSinceEpoch}',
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
    _syncModeController.close();
    _realtimeChangeController.close();
  }
}
