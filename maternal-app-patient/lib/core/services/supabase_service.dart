import 'package:chiguru_app_interface/core/services/env_config_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseService {
  static SupabaseClient? _client;

  static bool get isConfigured => _client != null;

  static SupabaseClient? get clientOrNull => _client;

  static Future<void> initializeIfConfigured() async {
    if (!EnvConfigService.hasSupabaseConfig) {
      debugPrint('SupabaseService: .env missing Supabase config; running offline-first.');
      return;
    }

    try {
      await Supabase.initialize(
        url: EnvConfigService.supabaseUrl,
        anonKey: EnvConfigService.supabaseAnonKey,
      );
      _client = Supabase.instance.client;
    } catch (e) {
      debugPrint('SupabaseService initialization warning: $e');
    }
  }

  static SupabaseClient get client {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Supabase has not been initialized. Add valid values to .env before using the client.',
      );
    }
    return client;
  }
}

/// Unified Supabase synchronization adapter writing to the shared Chiguru tables.
class SupabaseClinicalSyncService implements IClinicalSyncService {
  static final SupabaseClinicalSyncService instance =
      SupabaseClinicalSyncService._();
  SupabaseClinicalSyncService._();

  SupabaseClient? get _client => SupabaseService.clientOrNull;

  @override
  Future<void> syncVitalsReading(VitalsReading reading) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(ChiguruSchema.vitalsLogsTable).upsert(reading.toJson());
    } catch (e) {
      debugPrint('Supabase vitals sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncEpdsRecord(EpdsRecord record) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.epdsAssessmentsTable)
          .upsert(record.toJson());
    } catch (e) {
      debugPrint('Supabase EPDS sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncSubjectiveCheckin(SubjectiveCheckin checkin) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.subjectiveCheckinsTable)
          .upsert(checkin.toJson());
    } catch (e) {
      debugPrint('Supabase checkin sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncPrescriptionAlert(PrescriptionAlert alert) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.prescriptionsTable)
          .upsert(alert.toJson());
    } catch (e) {
      debugPrint('Supabase prescription sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncMedMeshAlert(MedMeshEmergencyPacket packet) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.medmeshAlertsTable)
          .upsert(packet.toJson());
    } catch (e) {
      debugPrint('Supabase MedMesh alert sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncDigitalTwinForecast(DigitalTwinForecast forecast) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.digitalTwinForecastsTable)
          .upsert(forecast.toJson());
    } catch (e) {
      debugPrint('Supabase Digital Twin sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncVoiceTriageResult(VoiceTriageResult result) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.voiceTriageLogsTable)
          .upsert(result.toJson());
    } catch (e) {
      debugPrint('Supabase Voice Triage sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncAnemiaScreening(AnemiaScreeningResult result) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.anemiaScreeningsTable)
          .upsert(result.toJson());
    } catch (e) {
      debugPrint('Supabase Anemia Screening sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncCameraPpgReading(CameraPpgReading reading) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.cameraPpgLogsTable)
          .upsert(reading.toJson());
    } catch (e) {
      debugPrint('Supabase Camera PPG sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncDopplerNstResult(DopplerNstResult result) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.dopplerNstStripsTable)
          .upsert(result.toJson());
    } catch (e) {
      debugPrint('Supabase Doppler NST sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncKickContractionLog(FetalKickContractionLog log) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.kickContractionLogsTable)
          .upsert(log.toJson());
    } catch (e) {
      debugPrint('Supabase Kick/Contraction sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncPphShockAssessment(PphShockAssessment assessment) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.pphShockAssessmentsTable)
          .upsert(assessment.toJson());
    } catch (e) {
      debugPrint('Supabase PPH Shock sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncCufflessPttReading(CufflessPttReading reading) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.cufflessPttLogsTable)
          .upsert(reading.toJson());
    } catch (e) {
      debugPrint('Supabase Cuffless PTT sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncBloodLossGravimetricLog(BloodLossGravimetricLog log) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.bloodLossLogsTable)
          .upsert(log.toJson());
    } catch (e) {
      debugPrint('Supabase Blood Loss sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncPostnatalVisionScreening(
      PostnatalVisionScreening screening) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.postnatalVisionScreeningsTable)
          .upsert(screening.toJson());
    } catch (e) {
      debugPrint('Supabase Postnatal Vision sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncMetabolicGlycemicLog(MetabolicGlycemicLog log) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.metabolicGlycemicLogsTable)
          .upsert(log.toJson());
    } catch (e) {
      debugPrint('Supabase Metabolic Glycemic sync queued/skipped: $e');
    }
  }

  @override
  Future<void> syncAshaFieldVisitLog(AshaFieldVisitLog log) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.ashaFieldVisitsTable)
          .upsert(log.toJson());
    } catch (e) {
      debugPrint('Supabase ASHA field visit sync queued/skipped: $e');
    }
  }

  @override
  Future<List<AmbulanceDispatchPlan>> fetchAmbulanceDispatches(
      String patientId) async {
    final client = _client;
    if (client == null) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.ambulanceDispatchesTable)
          .select()
          .eq('patient_id', patientId)
          .order('created_at', ascending: false);
      return (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(AmbulanceDispatchPlan.fromJson)
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchAmbulanceDispatches error: $e');
      return const [];
    }
  }

  @override
  Stream<List<AmbulanceDispatchPlan>> watchAmbulanceDispatches(
      String patientId) {
    final client = _client;
    if (client == null) {
      return Stream.value(const []);
    }
    try {
      return client
          .from(ChiguruSchema.ambulanceDispatchesTable)
          .stream(primaryKey: ['id'])
          .eq('patient_id', patientId)
          .order('created_at', ascending: false)
          .map((rows) => rows.map(AmbulanceDispatchPlan.fromJson).toList());
    } catch (e) {
      debugPrint('Supabase watchAmbulanceDispatches error: $e');
      return Stream.value(const []);
    }
  }

  @override
  Future<List<ClinicalReferralPacket>> fetchClinicalReferralPackets(
      String patientId) async {
    final client = _client;
    if (client == null) return const [];
    try {
      final rows = await client
          .from(ChiguruSchema.clinicalReferralPacketsTable)
          .select()
          .eq('patient_id', patientId)
          .order('generated_at', ascending: false);
      return (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ClinicalReferralPacket.fromJson)
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchClinicalReferralPackets error: $e');
      return const [];
    }
  }

  @override
  Stream<List<ClinicalReferralPacket>> watchClinicalReferralPackets(
      String patientId) {
    final client = _client;
    if (client == null) {
      return Stream.value(const []);
    }
    try {
      return client
          .from(ChiguruSchema.clinicalReferralPacketsTable)
          .stream(primaryKey: ['packet_id'])
          .eq('patient_id', patientId)
          .order('generated_at', ascending: false)
          .map((rows) => rows.map(ClinicalReferralPacket.fromJson).toList());
    } catch (e) {
      debugPrint('Supabase watchClinicalReferralPackets error: $e');
      return Stream.value(const []);
    }
  }

  @override
  Future<void> syncFetalWombTwinSnapshot(
      FetalWombTwinSnapshot snapshot) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(ChiguruSchema.fetalWombTwinsTable)
          .upsert(snapshot.toJson());
    } catch (e) {
      debugPrint('Supabase fetal womb twin sync queued/skipped: $e');
    }
  }
}
