import 'package:chiguru_app_interface/core/services/asha_cohort_service.dart';
import 'package:chiguru_app_interface/core/services/demo_cohort_bootstrapper.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_suite_quick_grid.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Shared ChiguruTheme & Live DemoCohortBootstrapper', () {
    test('ChiguruTheme exposes canonical tokens and Material 3 themes', () {
      expect(ChiguruTheme.emeraldPrimary, const Color(0xFF0D6E52));
      expect(ChiguruTheme.terracottaAccent, const Color(0xFFD96B43));
      expect(ChiguruTheme.lightTheme.useMaterial3, isTrue);
      expect(ChiguruTheme.darkTheme.useMaterial3, isTrue);
    });

    test('syncLiveCohortFromCloud does not fabricate static data when offline',
        () async {
      SharedPreferences.setMockInitialValues({});
      await LocalAuthService.initialize();

      final synced = await DemoCohortBootstrapper.syncLiveCohortFromCloud();
      expect(synced, isFalse);

      final mothers = await AshaCohortService.instance
          .getCachedAssignedMothers(DemoCohortBootstrapper.demoAshaWorkerId);
      expect(mothers, isEmpty);
    });

    test('seedIfOfflineOrUnconfigured does not inject static fake data',
        () async {
      SharedPreferences.setMockInitialValues({});
      await LocalAuthService.initialize();

      final seeded = await DemoCohortBootstrapper.seedIfOfflineOrUnconfigured();
      expect(seeded, isFalse);
      final mothers = await AshaCohortService.instance
          .getCachedAssignedMothers(DemoCohortBootstrapper.demoAshaWorkerId);
      expect(mothers, isEmpty);
    });

    testWidgets(
        'renders ChiguruRiskBadge, ChiguruSectionCard, ClinicalSuiteQuickGrid and ClinicalDecisionSupportBanner',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ChiguruTheme.lightTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ChiguruSectionCard(
                    title: 'Live Cohort Card',
                    trailing: ChiguruRiskBadge(severity: RiskSeverity.critical),
                    child: Text('Synced from Supabase'),
                  ),
                  ClinicalSuiteQuickGrid(),
                ],
              ),
            ),
            bottomNavigationBar: ClinicalDecisionSupportBanner(),
          ),
        ),
      );

      expect(find.text('Live Cohort Card'), findsOneWidget);
      expect(find.text('P0 CRITICAL'), findsOneWidget);
      expect(find.text('Chiguru AI Clinical Suite'), findsOneWidget);
      expect(find.text('14 Tools'), findsOneWidget);
      expect(
        find.text(
            'Clinical Decision Support — Not an Independent Medical Diagnosis'),
        findsOneWidget,
      );
    });
  });
}
