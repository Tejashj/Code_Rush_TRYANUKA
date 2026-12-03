import 'package:chiguru_app_interface/core/services/asha_cohort_service.dart';
import 'package:chiguru_app_interface/core/services/demo_cohort_bootstrapper.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_suite_quick_grid.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 10A DemoCohortBootstrapper & Clinical Suite UI', () {
    test('seeds 4 Malnad mothers and 7-day rolling vitals baselines', () async {
      SharedPreferences.setMockInitialValues({});
      await LocalAuthService.initialize();

      final seeded =
          await DemoCohortBootstrapper.seedIfOfflineOrUnconfigured(force: true);
      expect(seeded, isTrue);
      expect(DemoCohortBootstrapper.isSeeded, isTrue);

      final mothers = await AshaCohortService.instance
          .getCachedAssignedMothers(DemoCohortBootstrapper.demoAshaWorkerId);
      expect(mothers.length, 4);
      expect(
        mothers.map((m) => m.id),
        containsAll([
          'pat_lakshmi_bai',
          'pat_meena_kumari',
          'pat_anitha_gowda',
          'pat_divya_shetty',
        ]),
      );

      expect(LocalAuthService.effectivePatientId, 'pat_lakshmi_bai');

      final lakshmiHistory = await PersonalBaselineEngine.instance
          .loadLast7DaysReadings('pat_lakshmi_bai');
      expect(lakshmiHistory.length, 7);

      final baseline = PersonalBaselineEngine.instance
          .computeBaselineFromReadings(
        lakshmiHistory.sublist(0, 5),
        currentSystolic: 128.0,
        currentDiastolic: 84.0,
      );
      expect(baseline.bpDriftDelta, greaterThan(15.0));
      expect(baseline.hasPersonalDriftAlert, isTrue);
    });

    testWidgets('renders ClinicalSuiteQuickGrid and ClinicalDecisionSupportBanner',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ClinicalSuiteQuickGrid(),
            ),
            bottomNavigationBar: ClinicalDecisionSupportBanner(),
          ),
        ),
      );

      expect(find.text('Chiguru AI Clinical Suite'), findsOneWidget);
      expect(find.text('12 Tools'), findsOneWidget);
      expect(find.text('Digital Twin'), findsOneWidget);
      expect(find.text('Voice Triage'), findsOneWidget);
      expect(find.text('Anemia CV'), findsOneWidget);
      expect(find.text('Demo & ESP32'), findsOneWidget);
      expect(
        find.text(
            'Clinical Decision Support — Not an Independent Medical Diagnosis'),
        findsOneWidget,
      );
    });
  });
}
