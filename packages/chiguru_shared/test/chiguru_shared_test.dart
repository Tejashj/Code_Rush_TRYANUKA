import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:test/test.dart';

void main() {
  group('chiguru_shared domain contracts', () {
    test('RiskSeverity maps 0-100 risk scores accurately', () {
      expect(RiskSeverity.fromScore(0.0), RiskSeverity.low);
      expect(RiskSeverity.fromScore(24.9), RiskSeverity.low);
      expect(RiskSeverity.fromScore(25.0), RiskSeverity.moderate);
      expect(RiskSeverity.fromScore(50.0), RiskSeverity.high);
      expect(RiskSeverity.fromScore(80.0), RiskSeverity.critical);
      expect(RiskSeverity.fromScore(150.0), RiskSeverity.critical);
    });

    test('ChiguruSchema liveAlertPath sanitizes district and patient ID', () {
      expect(
        ChiguruSchema.liveAlertPath(district: 'malnad.east', patientId: 'p#1'),
        'live_alerts/malnad_east/p_1',
      );
    });

    test('MaternalProfile roundtrips JSON for ASHA and Mother roles', () {
      const profile = MaternalProfile(
        id: 'u1',
        role: ChiguruUserRole.ashaWorker,
        fullName: 'Kavitha',
        phoneNumber: '+919876543210',
        district: 'malnad',
      );
      final parsed = MaternalProfile.fromJson(profile.toJson());
      expect(parsed, profile);
    });

    test('DigitalTwinForecast and ChiguruSchema serialize cleanly', () {
      expect(ChiguruSchema.digitalTwinForecastsTable, 'digital_twin_forecasts');
      expect(ChiguruSchema.voiceTriageLogsTable, 'voice_triage_logs');

      final forecast = DigitalTwinForecast(
        id: 'dt_1',
        patientId: 'p1',
        computedAt: DateTime.utc(2026, 12, 3, 10),
        preeclampsiaRisk72h: 68.5,
        pretermRisk72h: 24.0,
        personalBpBaselineSystolic: 112.0,
        personalBpBaselineDiastolic: 72.0,
        bpDriftDelta: 18.0,
        activeModalityCount: 5,
        contributingFactors: const ['BP drift +18 mmHg above baseline'],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(
            hoursAhead: 24,
            preeclampsiaRisk: 52.0,
            pretermRisk: 20.0,
          ),
          DigitalTwinTrajectoryPoint(
            hoursAhead: 72,
            preeclampsiaRisk: 68.5,
            pretermRisk: 24.0,
          ),
        ],
      );
      expect(DigitalTwinForecast.fromJson(forecast.toJson()), forecast);
    });

    test('VoiceTriageResult roundtrips JSON', () {
      final result = VoiceTriageResult(
        id: 'vt_1',
        patientId: 'p1',
        transcript: 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ',
        detectedLanguage: 'kn',
        extractedSymptoms: const {'headache': 'forehead', 'blurred_vision': true},
        urgencyLevel: RiskSeverity.critical,
        triggeredSos: true,
        recordedAt: DateTime.utc(2026, 12, 3, 10),
      );
      expect(VoiceTriageResult.fromJson(result.toJson()), result);
    });
  });
}
