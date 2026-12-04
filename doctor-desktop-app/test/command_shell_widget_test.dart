import 'package:chiguru_doctor_desktop/app.dart';
import 'package:chiguru_doctor_desktop/core/providers/service_providers.dart';
import 'package:chiguru_doctor_desktop/core/services/desktop_device_identity_service.dart';
import 'package:chiguru_doctor_desktop/features/gateway/providers/gateway_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDeviceIdentityNotifier extends DeviceIdentityNotifier {
  _FakeDeviceIdentityNotifier(super.service) {
    state = AsyncValue.data(
      DesktopDeviceIdentity(
        deviceId: 'phc-gw-test0001',
        phcLabel: 'Thirthahalli PHC Command Desk',
        signingPublicKeyBase64: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
        signingPrivateKeyBase64: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
        encryptionPublicKeyBase64: 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
        encryptionPrivateKeyBase64: 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
        createdAt: DateTime.utc(2026, 12, 3, 10, 0),
      ),
    );
  }

  @override
  Future<void> load() async {}
}

void main() {
  testWidgets(
      'CommandShell navigates across all 4 clinical views and acknowledges P0 alerts',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          alarmMutedProvider.overrideWith((ref) => true),
          gatewayDeviceIdentityProvider.overrideWith(
            (ref) => _FakeDeviceIdentityNotifier(
              DesktopDeviceIdentityService(),
            ),
          ),
        ],
        child: const ChiguruDoctorDesktopApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Triage Queue is initial view with seeded Chiguru alerts
    expect(find.text('CHIGURU PHC'), findsOneWidget);
    expect(find.text('Kavitha Hegde'), findsWidgets);
    expect(find.text('Acknowledge P0'), findsOneWidget);

    // Acknowledge the active P0 alert from the banner
    await tester.tap(find.text('Acknowledge P0'));
    await tester.pump(const Duration(milliseconds: 200));

    // 2. Navigate to Cohort Registry & ASHA Field Ops tab
    await tester.tap(find.text('Cohort Registry'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('MOTHER'), findsOneWidget);
    expect(find.text('Thirthahalli PHC'), findsWidgets);

    await tester.tap(find.text('ASHA Field Ops & Sync Telemetry'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('Live ASHA Household Visits & Delay-Tolerant Sync Telemetry'),
      findsOneWidget,
    );
    expect(find.text('MedMesh Multi-Hop'), findsWidgets);

    // 3. Navigate to Patient Inspector
    await tester.tap(find.text('Patient Inspector'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Guardrailed SBAR Clinical Triage Brief'),
      findsOneWidget,
    );
    expect(
      find.text('72-Hour Digital Twin Trajectory & Personal Baseline Drift'),
      findsOneWidget,
    );
    expect(
      find.text('Vernacular Voice Triage Feed (Kannada / Hindi / English)'),
      findsOneWidget,
    );
    expect(
      find.text('Vitals Telemetry History (BP, Heart Rate & SpO₂)'),
      findsOneWidget,
    );
    expect(find.text('EPDS Postnatal Mental Health Trend'), findsOneWidget);
    expect(
      find.text('Chiguru Monsoon & Terrain Ambulance Dispatch'),
      findsOneWidget,
    );
    expect(
      find.text('Generate Official RCH Referral Handover Slip'),
      findsOneWidget,
    );
    expect(
      find.text('PPH Compensatory Reserve Early-Warning Console'),
      findsOneWidget,
    );
    expect(
      find.text('Quantitative Blood-Loss (mL) PPH Audit'),
      findsOneWidget,
    );
    expect(
      find.text('Postnatal Neonatal Jaundice & C-Section Incision Triage'),
      findsOneWidget,
    );
    expect(
      find.text('Beat-to-Beat PTT & Arterial Stiffness Chart'),
      findsOneWidget,
    );
    expect(
      find.text('Remote 20-Min NST Strip & Fetal Variability Viewer'),
      findsOneWidget,
    );
    expect(
      find.text('Fetal Kick Velocity & Contraction Monitor'),
      findsOneWidget,
    );
    expect(
      find.text('Remote Camera-PPG Waveform & Vitals Inspector'),
      findsOneWidget,
    );
    expect(
      find.text('Anemia Screening & Iron-Sucrose Referral Status'),
      findsOneWidget,
    );
    expect(
      find.text('Gestational Diabetes (GDM) & Thyroid Metabolic Console'),
      findsOneWidget,
    );
    expect(
      find.text('Prescription Safety Flags (OCR + Pregnancy Guardrails)'),
      findsOneWidget,
    );

    // 4. Navigate to Anemia Queue
    await tester.tap(find.text('Anemia Queue'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hb 6.4 g/dL'), findsOneWidget);
    expect(
      find.text('Approve IV Iron Sucrose / Blood-Bank Slot'),
      findsWidgets,
    );

    // 5. Navigate to Referral & Fleet
    await tester.tap(find.text('Referral & Fleet'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text(
        'Chiguru PHC / CHC-FRU / Tertiary Bed, NICU, O-Neg Blood & MgSO4 Readiness Matrix',
      ),
      findsOneWidget,
    );
    expect(find.text('McGann District Tertiary Hospital & NICU'), findsWidgets);

    // 6. Navigate to RCH Audit
    await tester.tap(find.text('RCH Audit'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('High-Risk Cohort Stratification Across Chiguru'),
      findsOneWidget,
    );
    expect(find.text('Export NHM Monthly Line-List CSV'), findsOneWidget);

    // 7. Navigate to MedMesh Gateway
    await tester.tap(find.text('MedMesh Gateway'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Persisted PHC Gateway DeviceIdentity (Ed25519 + X25519)'),
      findsOneWidget,
    );
    expect(find.text('phc-gw-test0001'), findsOneWidget);
    expect(find.text('Connected Local MedMesh Sink Nodes'), findsOneWidget);
    expect(find.text('Synced Delay-Tolerant Packets (DTN Audit Log)'), findsOneWidget);
  });
}
