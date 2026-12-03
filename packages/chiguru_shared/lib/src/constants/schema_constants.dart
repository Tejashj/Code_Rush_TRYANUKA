/// Unified Supabase table names, Firebase RTDB paths, and storage buckets
/// shared across the Mother/ASHA app and the Doctor Desktop app.
abstract final class ChiguruSchema {
  // --- Supabase Tables ---
  static const String profilesTable = 'profiles';
  static const String ashaAssignmentsTable = 'asha_assignments';
  static const String vitalsLogsTable = 'vitals_logs';
  static const String epdsAssessmentsTable = 'epds_assessments';
  static const String subjectiveCheckinsTable = 'subjective_checkins';
  static const String prescriptionsTable = 'prescriptions';
  static const String medmeshAlertsTable = 'medmesh_alerts';
  static const String appointmentsTable = 'appointments';
  static const String dailyLogsTable = 'daily_logs';
  static const String biometricDataTable = 'biometric_data';
  static const String digitalTwinForecastsTable = 'digital_twin_forecasts';
  static const String voiceTriageLogsTable = 'voice_triage_logs';
  static const String anemiaScreeningsTable = 'anemia_screenings';
  static const String cameraPpgLogsTable = 'camera_ppg_logs';
  static const String dopplerNstStripsTable = 'doppler_nst_strips';
  static const String kickContractionLogsTable = 'kick_contraction_logs';
  static const String pphShockAssessmentsTable = 'pph_shock_assessments';
  static const String cufflessPttLogsTable = 'cuffless_ptt_logs';
  static const String bloodLossLogsTable = 'blood_loss_logs';
  static const String postnatalVisionScreeningsTable =
      'postnatal_vision_screenings';
  static const String ambulanceDispatchesTable = 'ambulance_dispatches';
  static const String facilityReadinessTable = 'facility_readiness';
  static const String metabolicGlycemicLogsTable = 'metabolic_glycemic_logs';
  static const String ashaFieldVisitsTable = 'asha_field_visits';
  static const String clinicalReferralPacketsTable =
      'clinical_referral_packets';
  static const String fetalWombTwinsTable = 'fetal_womb_twin_snapshots';

  // --- Supabase Storage Buckets ---
  static const String patientDocumentsBucket = 'patient_documents';

  // --- Firebase Realtime Database Paths ---
  static const String liveAlertsRoot = 'live_alerts';
  static const String fcmTokensRoot = 'fcm_tokens';

  static String liveAlertPath({
    required String district,
    required String patientId,
  }) {
    final safeDistrict = district.trim().isEmpty ? 'default_district' : _sanitizeKey(district);
    final safePatient = _sanitizeKey(patientId);
    return '$liveAlertsRoot/$safeDistrict/$safePatient';
  }

  static String _sanitizeKey(String input) =>
      input.replaceAll(RegExp(r'[.#$\[\]/]'), '_');

  // --- Care Orchestrator Additive Supabase Tables ---
  static const String careAppointmentsTable = 'care_appointments';
  static const String labTestBookingsTable = 'lab_test_bookings';
  static const String maternalImmunizationsTable = 'maternal_immunizations';
  static const String specialistAgentLogsTable = 'specialist_agent_logs';
  static const String phcStockoutHeatmapTable = 'phc_stockout_heatmap';
  static const String esp32FsrHrLogsTable = 'esp32_fsr_hr_logs';
}
