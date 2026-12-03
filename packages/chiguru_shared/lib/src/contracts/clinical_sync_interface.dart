import '../models/anemia_screening_result.dart';
import '../models/blood_loss_gravimetric_log.dart';
import '../models/camera_ppg_reading.dart';
import '../models/cuffless_ptt_reading.dart';
import '../models/digital_twin_forecast.dart';
import '../models/doppler_nst_result.dart';
import '../models/epds_record.dart';
import '../models/fetal_kick_contraction_log.dart';
import '../models/medmesh_emergency_packet.dart';
import '../models/postnatal_vision_screening.dart';
import '../models/pph_shock_assessment.dart';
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
  Future<void> syncAnemiaScreening(AnemiaScreeningResult result);
  Future<void> syncCameraPpgReading(CameraPpgReading reading);
  Future<void> syncDopplerNstResult(DopplerNstResult result);
  Future<void> syncKickContractionLog(FetalKickContractionLog log);
  Future<void> syncPphShockAssessment(PphShockAssessment assessment);
  Future<void> syncCufflessPttReading(CufflessPttReading reading);
  Future<void> syncBloodLossGravimetricLog(BloodLossGravimetricLog log);
  Future<void> syncPostnatalVisionScreening(PostnatalVisionScreening screening);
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
