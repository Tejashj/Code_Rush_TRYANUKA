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
        ChiguruSchema.liveAlertPath(district: 'chiguru.east', patientId: 'p#1'),
        'live_alerts/chiguru_east/p_1',
      );
    });

    test('MaternalProfile roundtrips JSON for ASHA and Mother roles', () {
      const profile = MaternalProfile(
        id: 'u1',
        role: ChiguruUserRole.ashaWorker,
        fullName: 'Kavitha',
        phoneNumber: '+919876543210',
        district: 'chiguru',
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

    test('AnemiaScreeningResult and CameraPpgReading roundtrip JSON', () {
      expect(ChiguruSchema.anemiaScreeningsTable, 'anemia_screenings');
      expect(ChiguruSchema.cameraPpgLogsTable, 'camera_ppg_logs');

      final anemia = AnemiaScreeningResult(
        id: 'an_1',
        patientId: 'p1',
        scannedAt: DateTime.utc(2026, 12, 3, 12),
        captureSite: AnemiaCaptureSite.conjunctiva,
        estimatedHbGdl: 6.8,
        anemiaTier: AnemiaTier.fromHb(6.8),
        confidenceScore: 0.91,
        whiteBalanceCalibrated: true,
        needsIronSucroseReferral: true,
      );
      expect(anemia.anemiaTier, AnemiaTier.severe);
      expect(AnemiaScreeningResult.fromJson(anemia.toJson()), anemia);

      final ppg = CameraPpgReading(
        id: 'ppg_1',
        patientId: 'p1',
        recordedAt: DateTime.utc(2026, 12, 3, 12),
        heartRateBpm: 82.5,
        hrvRmssdMs: 36.2,
        estimatedSpo2: 98.1,
        estimatedSystolicBp: 118.0,
        estimatedDiastolicBp: 76.0,
        signalQualityIndex: 0.89,
        waveformSamples: const [0.1, 0.4, 0.9, 0.3],
      );
      expect(CameraPpgReading.fromJson(ppg.toJson()), ppg);
    });

    test('DopplerNstResult and FetalKickContractionLog roundtrip JSON', () {
      expect(ChiguruSchema.dopplerNstStripsTable, 'doppler_nst_strips');
      expect(ChiguruSchema.kickContractionLogsTable, 'kick_contraction_logs');

      final nst = DopplerNstResult(
        id: 'nst_1',
        patientId: 'p1',
        recordedAt: DateTime.utc(2026, 12, 3, 14),
        baselineFhrBpm: 142.0,
        shortTermVariabilityMs: 11.4,
        accelerationsCount: 3,
        decelerationsCount: 0,
        nstClassification: NstClassification.reactive,
        fhrTraceBpm: const [140.0, 144.0, 158.0, 142.0],
        isSimulatedSource: true,
      );
      expect(DopplerNstResult.fromJson(nst.toJson()), nst);

      final kick = FetalKickContractionLog(
        id: 'kc_1',
        patientId: 'p1',
        sessionStart: DateTime.utc(2026, 12, 3, 14),
        durationMinutes: 35.0,
        fetalKickCount: 12,
        contractionCount: 2,
        avgContractionIntervalSec: 420.0,
        avgContractionDurationSec: 45.0,
        laborStageInference: LaborStageInference.prodromal,
        reducedMovementAlert: false,
      );
      expect(FetalKickContractionLog.fromJson(kick.toJson()), kick);
    });

    test('PphShockAssessment and CufflessPttReading roundtrip JSON', () {
      expect(ChiguruSchema.pphShockAssessmentsTable, 'pph_shock_assessments');
      expect(ChiguruSchema.cufflessPttLogsTable, 'cuffless_ptt_logs');

      final pph = PphShockAssessment(
        id: 'pph_1',
        patientId: 'p1',
        assessedAt: DateTime.utc(2026, 12, 3, 15),
        heartRateBpm: 122.0,
        systolicBp: 106.0,
        shockIndex: 1.15,
        ppgPerfusionIndex: 0.52,
        dicroticNotchPresent: false,
        compensatoryReserveScore: 28.0,
        riskTier: PphRiskTier.preCrashWarning,
        estimatedMinutesToDecompensation: 18,
      );
      expect(PphShockAssessment.fromJson(pph.toJson()), pph);

      final ptt = CufflessPttReading(
        id: 'ptt_1',
        patientId: 'p1',
        recordedAt: DateTime.utc(2026, 12, 3, 15),
        pttMilliseconds: 205.0,
        pulseWaveVelocityMs: 6.8,
        estimatedSystolicBp: 124.0,
        estimatedDiastolicBp: 80.0,
        arterialStiffnessIndex: 1.12,
        calibrationSource: 'oscillometric_cuff',
      );
      expect(CufflessPttReading.fromJson(ptt.toJson()), ptt);
    });

    test('BloodLossGravimetricLog and PostnatalVisionScreening roundtrip JSON', () {
      expect(ChiguruSchema.bloodLossLogsTable, 'blood_loss_logs');
      expect(
        ChiguruSchema.postnatalVisionScreeningsTable,
        'postnatal_vision_screenings',
      );

      final bloodLog = BloodLossGravimetricLog(
        id: 'bl_1',
        patientId: 'p1',
        capturedAt: DateTime.utc(2026, 12, 3, 16),
        estimatedVolumeMl: 185.0,
        cumulative24hMl: 540.0,
        lochiaStage: LochiaStage.hemorrhagic,
        referenceCalibrated: true,
        pphAlertTriggered: true,
      );
      expect(BloodLossGravimetricLog.fromJson(bloodLog.toJson()), bloodLog);

      final vision = PostnatalVisionScreening(
        id: 'pv_1',
        patientId: 'p1',
        scannedAt: DateTime.utc(2026, 12, 3, 16),
        screeningType: PostnatalScreeningType.neonatalJaundice,
        bilirubinMgDl: 16.4,
        jaundiceZone: JaundiceZone.palmsSolesCritical,
        confidenceScore: 0.9,
        urgentReferralRequired: true,
      );
      expect(PostnatalVisionScreening.fromJson(vision.toJson()), vision);
    });
  });
}
