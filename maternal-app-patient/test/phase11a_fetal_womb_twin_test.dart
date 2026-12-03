import 'package:chiguru_app_interface/core/services/demo_cohort_bootstrapper.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/screens/fetal_womb_twin_screen.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/services/fetal_womb_twin_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 11A FetalWombTwinSnapshot & Engine', () {
    test('FetalWombTwinSnapshot roundtrips JSON cleanly', () {
      final snap = FetalWombTwinSnapshot(
        id: 'snap_1',
        patientId: 'pat_lakshmi_bai',
        recordedAt: DateTime.utc(2026, 12, 3, 12),
        gestationalWeeks: 34,
        estimatedFetalWeightGrams: 2240,
        growthPercentile: 44.5,
        biparietalDiameterMm: 84.2,
        headCircumferenceMm: 304.8,
        abdominalCircumferenceMm: 296.4,
        femurLengthMm: 65.1,
        fetalHeartRateBpm: 146,
        placentalPerfusionScore: 68.0,
        amnioticFluidIndexCm: 13.2,
        fetalPresentation: FetalPresentation.cephalic,
        uterineToneState: UterineToneState.braxtonHicks,
        movementActivityLevel: 76,
        clinicalStageNotes: 'Test stage note',
        isProjectedForecast: true,
      );

      final roundtrip = FetalWombTwinSnapshot.fromJson(snap.toJson());
      expect(roundtrip, equals(snap));
    });

    test('reconstructs W12..GA..+72h timeline and models perfusion + What-If recovery',
        () {
      final engine = FetalWombTwinEngine.instance;

      final stressed = engine.buildLongitudinalTimeline(
        patientId: 'pat_lakshmi_bai',
        currentGestationalWeeks: 34,
        bpDriftDelta: 18.0,
        latestAnemia: AnemiaScreeningResult(
          id: 'a1',
          patientId: 'pat_lakshmi_bai',
          scannedAt: DateTime.now().toUtc(),
          captureSite: AnemiaCaptureSite.conjunctiva,
          estimatedHbGdl: 6.4,
          anemiaTier: AnemiaTier.severe,
          confidenceScore: 0.91,
          whiteBalanceCalibrated: true,
          needsIronSucroseReferral: true,
        ),
        simulateTreatment: false,
      );

      expect(stressed.first.gestationalWeeks, 12);
      expect(stressed.last.isProjectedForecast, isTrue);
      expect(stressed.last.gestationalWeeks, 34);

      final simulated = engine.buildLongitudinalTimeline(
        patientId: 'pat_lakshmi_bai',
        currentGestationalWeeks: 34,
        bpDriftDelta: 18.0,
        latestAnemia: AnemiaScreeningResult(
          id: 'a1',
          patientId: 'pat_lakshmi_bai',
          scannedAt: DateTime.now().toUtc(),
          captureSite: AnemiaCaptureSite.conjunctiva,
          estimatedHbGdl: 6.4,
          anemiaTier: AnemiaTier.severe,
          confidenceScore: 0.91,
          whiteBalanceCalibrated: true,
          needsIronSucroseReferral: true,
        ),
        simulateTreatment: true,
      );

      expect(
        simulated.last.placentalPerfusionScore,
        greaterThan(stressed.last.placentalPerfusionScore),
      );
    });

    test('elevated DIPSI glucose shifts fetal growth percentile upward', () {
      final engine = FetalWombTwinEngine.instance;
      final normal = engine.buildLongitudinalTimeline(
        patientId: 'pat_normal',
        currentGestationalWeeks: 36,
      );
      final gdm = engine.buildLongitudinalTimeline(
        patientId: 'pat_divya_shetty',
        currentGestationalWeeks: 36,
        latestMetabolic: MetabolicGlycemicLog(
          id: 'm1',
          patientId: 'pat_divya_shetty',
          recordedAt: DateTime.now().toUtc(),
          fastingGlucoseMgDl: 108,
          postprandial1hMgDl: 192,
          postprandial2hMgDl: 162,
          tshMiuL: 2.5,
          dietaryAdherenceScore: 80,
          ogtt75gFlag: true,
          gdmRiskTier: GdmRiskTier.gdmInsulinReview,
        ),
      );

      expect(
        gdm[gdm.length - 2].growthPercentile,
        greaterThan(normal[normal.length - 2].growthPercentile),
      );
    });
  });

  group('Phase 11A FetalWombTwinScreen Widget', () {
    testWidgets('renders 3D viewport, scrubber, controls, and biometrics',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await LocalAuthService.initialize();
      await DemoCohortBootstrapper.seedIfOfflineOrUnconfigured(force: true);

      await tester.pumpWidget(
        const MaterialApp(home: FetalWombTwinScreen()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('4D Fetal & Womb Digital Twin'), findsOneWidget);
      expect(find.text('Gestational Time-Travel Scrubber'), findsOneWidget);
      expect(find.text('Uterine X-Ray Opacity'), findsOneWidget);
      expect(find.text('Show Healthy Reference Ghost'), findsOneWidget);
      expect(find.text('What-If Treatment Simulator'), findsOneWidget);
      expect(find.text('EFW'), findsOneWidget);
      expect(find.text('Perfusion'), findsOneWidget);
    });
  });
}
