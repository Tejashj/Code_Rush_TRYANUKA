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
}
