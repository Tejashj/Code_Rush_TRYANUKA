import '../models/digital_twin_forecast.dart';
import '../models/epds_record.dart';
import '../models/medmesh_emergency_packet.dart';
import '../models/prescription_alert.dart';
import '../models/subjective_checkin.dart';
import '../models/vitals_reading.dart';
import '../models/voice_triage_result.dart';

/// Backend-agnostic clinical synchronization contract (implemented by Supabase
/// and/or offline sync queues).
abstract interface class IClinicalSyncService {
  Future<void> syncVitalsReading(VitalsReading reading);
  Future<void> syncEpdsRecord(EpdsRecord record);
  Future<void> syncSubjectiveCheckin(SubjectiveCheckin checkin);
  Future<void> syncPrescriptionAlert(PrescriptionAlert alert);
  Future<void> syncMedMeshAlert(MedMeshEmergencyPacket packet);
  Future<void> syncDigitalTwinForecast(DigitalTwinForecast forecast);
  Future<void> syncVoiceTriageResult(VoiceTriageResult result);
}

/// Real-time push/RTDB broadcast contract for P0/P1 emergency alerts
/// (implemented via Firebase RTDB + FCM).
abstract interface class IRealtimeAlertBroadcaster {
  Future<void> initialize();
  Future<void> registerDeviceToken({
    required String userId,
    required String role,
    String? district,
  });
  Future<void> broadcastLiveAlert(MedMeshEmergencyPacket packet);
}
