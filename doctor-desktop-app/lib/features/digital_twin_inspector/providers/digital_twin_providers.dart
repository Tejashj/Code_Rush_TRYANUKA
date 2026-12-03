import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../models/hr_anomaly_alert.dart';

class DigitalTwinPatientData {
  final DigitalTwinForecast? forecast;
  final VitalsReading? latestVitals;
  final List<HrAnomalyAlert> hrAnomalies;
  final List<VoiceTriageResult> voiceLogs;

  const DigitalTwinPatientData({
    required this.forecast,
    required this.latestVitals,
    required this.hrAnomalies,
    required this.voiceLogs,
  });
}

/// Real-time stream trigger whenever `digital_twin_forecasts`, `voice_triage_logs`,
/// `hr_anomaly_alerts`, or `vitals_logs` updates in Supabase.
final digitalTwinRealtimeTickProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) =>
        table == ChiguruSchema.digitalTwinForecastsTable ||
        table == ChiguruSchema.voiceTriageLogsTable ||
        table == ChiguruSchema.vitalsLogsTable ||
        table == 'hr_anomaly_alerts',
  );
});

final digitalTwinPatientDataProvider =
    FutureProvider<DigitalTwinPatientData>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  ref.watch(digitalTwinRealtimeTickProvider);

  final supabase = ref.watch(supabaseDesktopServiceProvider);

  final remoteForecasts =
      await supabase.fetchDigitalTwinForecasts(patientId: patientId);
  final remoteVitals = await supabase.fetchVitalsLogs(patientId: patientId, limit: 10);
  final remoteHr = await supabase.fetchHrAnomalyAlerts(patientId: patientId);
  final remoteVoice = await supabase.fetchVoiceTriageLogs(patientId: patientId);

  final demoForecasts = DemoClinicalSeed.digitalTwinForecastsByPatient();
  final demoVitals = DemoClinicalSeed.vitalsHistoryByPatient();
  final demoHr = DemoClinicalSeed.hrAnomalyAlertsByPatient();
  final demoVoice = DemoClinicalSeed.voiceTriageLogsByPatient();

  final forecast =
      remoteForecasts.isNotEmpty ? remoteForecasts.first : demoForecasts[patientId];

  final vitalsList =
      remoteVitals.isNotEmpty ? remoteVitals : (demoVitals[patientId] ?? const []);
  final latestVitals = vitalsList.isNotEmpty ? vitalsList.last : null;

  final hrAlerts =
      remoteHr.isNotEmpty ? remoteHr : (demoHr[patientId] ?? const []);

  final voiceLogs =
      remoteVoice.isNotEmpty ? remoteVoice : (demoVoice[patientId] ?? const []);

  return DigitalTwinPatientData(
    forecast: forecast,
    latestVitals: latestVitals,
    hrAnomalies: hrAlerts,
    voiceLogs: voiceLogs,
  );
});

/// Tracks locally acknowledged Teammate 1 `hr_anomaly_alerts` IDs (works in
/// both Supabase live and offline Demo Fallback modes).
final acknowledgedHrAlertIdsProvider =
    StateProvider<Set<String>>((ref) => const {});
