import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_suite_quick_grid.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/dashboard/presentation/widgets/fetal_health_analysis_card.dart';
import 'package:chiguru_app_interface/features/digital_twin/presentation/widgets/digital_twin_dashboard_card.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/screens/fetal_womb_twin_screen.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/screens/home_screen.dart'
    as medmesh_app;
import 'package:chiguru_app_interface/features/metabolic_tracker/presentation/screens/metabolic_tracker_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/baby_position_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/vitals_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart';
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

class PatientDashboardScreen extends StatelessWidget {
  const PatientDashboardScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final activeName = LocalAuthService.activePatientName;
    final isAsha = LocalAuthService.isAshaWorker;

    return ChiguruClayScaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ChiguruClayCard(
              radius: 12,
              padding: const EdgeInsets.all(4),
              tint: ChiguruTheme.emeraldPrimary,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/logo-icons/logo.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Real-Time Dashboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: ChiguruTheme.inkPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8, right: 16),
            child: ChiguruClayCard(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              tint: ChiguruTheme.terracottaAccent,
              onTap: () => showVoiceTriageSheet(context),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.mic_rounded,
                    size: 16,
                    color: ChiguruTheme.terracottaAccent,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Triage',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: ChiguruTheme.terracottaAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),

            // Hero Summary Strip
            ChiguruClayCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              tint: ChiguruTheme.emeraldPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ChiguruTheme.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAsha
                                  ? 'Live Cohort Clinical Telemetry'
                                  : 'Live Maternal & Fetal Overview',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: ChiguruTheme.inkSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: ChiguruClay.insetWellDecoration(
                          context,
                          radius: 999,
                          tint: ChiguruTheme.riskNormal,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: ChiguruTheme.riskNormal,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Live',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: ChiguruTheme.emeraldPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ChiguruClayStatTile(
                          label: 'ESP32 Sensor',
                          value: 'FSR + ECG',
                          icon: Icons.sensors_rounded,
                          tint: ChiguruTheme.emeraldPrimary,
                          onTap: () =>
                              _push(context, const MaternalMonitoringScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChiguruClayStatTile(
                          label: 'Womb Twin',
                          value: '4D View',
                          icon: Icons.view_in_ar_rounded,
                          tint: const Color(0xFF0E7490),
                          onTap: () =>
                              _push(context, const FetalWombTwinScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChiguruClayStatTile(
                          label: '108 Dispatch',
                          value: 'RCH Slip',
                          icon: Icons.airport_shuttle_rounded,
                          tint: ChiguruTheme.terracottaAccent,
                          onTap: () =>
                              _push(context, const ReferralTrackerScreen()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),
            const ChiguruClaySectionHeader(
              title: 'Clinical Intelligence & Digital Twin',
              subtitle: 'Real-time fetal health & 72h risk trajectory',
            ),
            const SizedBox(height: 12),
            const FetalHealthAnalysisCard(),
            const SizedBox(height: 14),
            const DigitalTwinDashboardCard(),

            const SizedBox(height: 22),
            const ChiguruClaySectionHeader(
              title: 'Live Hardware & P2P Telemetry',
              subtitle: 'ESP32 sensors, BLE mesh & continuous monitoring',
            ),
            const SizedBox(height: 12),
            UnifiedCard(
              title: 'Live Maternal Sensor (FSR + ECG)',
              description:
                  'Connect to FSR-Monitor Wi-Fi (192.168.4.1) for real-time AD8232 ECG BPM and single-zone abdominal FSR pressure.',
              icon: Icons.sensors_rounded,
              buttonText: 'Open Live Sensor',
              onTap: () => _push(context, const MaternalMonitoringScreen()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'MedMesh Offline P2P Mesh',
              description:
                  'Decentralized Bluetooth LE emergency network. Active offline relay for rural maternal emergency alerts.',
              icon: Icons.wifi_tethering_rounded,
              isLoading: false,
              dataWidgets: const [
                DataChip(label: 'P2P Mesh Node', value: 'Active'),
                DataChip(label: 'Network Type', value: 'Bluetooth LE'),
              ],
              onTap: () => _push(context, const medmesh_app.HomeScreen()),
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'Continuous Monitoring (IoT + AI)',
              description:
                  'Track your real-time heart rate, blood pressure, and temperature to ensure maternal stability.',
              icon: Icons.monitor_heart_outlined,
              isLoading: false,
              dataWidgets: const [
                DataChip(label: 'Blood Pressure', value: '-- mmHg'),
                DataChip(label: 'Heart Rate', value: '-- bpm'),
              ],
              onTap: () => _push(context, const MultiSensorScreen()),
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'Fetal Monitoring',
              description:
                  'Keep a close watch on the baby\'s heart rate and movement activity metrics.',
              icon: Icons.child_care_outlined,
              isLoading: false,
              dataWidgets: const [DataChip(label: 'FHR', value: '-- bpm')],
              onTap: () => _push(context, const MultiSensorScreen()),
              cardType: CardType.monitoring,
            ),

            const SizedBox(height: 22),
            const ChiguruClaySectionHeader(
              title: 'Maternal Care & Diagnostics',
              subtitle: 'Referrals, metabolic tracking & AI imaging',
            ),
            const SizedBox(height: 12),
            UnifiedCard(
              title: 'Malnad 108 Referral & RCH Slip',
              description:
                  'Live ambulance ETA with Agumbe/Tunga monsoon hazards, doctor transfer orders, and official RCH handover slip.',
              icon: Icons.airport_shuttle_rounded,
              buttonText: 'Track 108 & RCH Slip',
              onTap: () => _push(context, const ReferralTrackerScreen()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'DIPSI GDM & Thyroid Tracker',
              description:
                  'Track fasting (<95) & 2h postprandial (<120 mg/dL) glucose, TSH, and Malnad low-GI ragi/millet meal plans.',
              icon: Icons.water_drop_rounded,
              buttonText: 'Open Metabolic Tracker',
              onTap: () => _push(context, const MetabolicTrackerScreen()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: '4D Fetal & Womb Digital Twin',
              description:
                  'Interactive 3D womb & fetus reconstruction with trimester time-travel and placental perfusion simulation.',
              icon: Icons.view_in_ar_rounded,
              buttonText: 'Open 4D Womb Twin',
              onTap: () => _push(context, const FetalWombTwinScreen()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'Baby Position Detection',
              description:
                  'Analyze ultrasound or physical scan data to determine the current orientation and head position of the baby.',
              icon: Icons.flip_camera_ios_outlined,
              buttonText: 'Classify Head Position',
              onTap: () => _push(context, const BabyHeadClassifier()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 14),
            UnifiedCard(
              title: 'Baby Anomaly Detection',
              description:
                  'Run offline ML anomaly screening across maternal heart rate, blood pressure, and vitals trends.',
              icon: Icons.auto_graph_rounded,
              buttonText: 'Classify Anomaly',
              onTap: () => _push(context, const VitalsAnomalyScreen()),
              cardType: CardType.action,
            ),
            const SizedBox(height: 22),
            const ClinicalSuiteQuickGrid(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'voice_triage_dashboard_fab',
        backgroundColor: ChiguruTheme.terracottaAccent,
        foregroundColor: Colors.white,
        onPressed: () => showVoiceTriageSheet(context),
        icon: const Icon(Icons.mic_rounded),
        label: const Text(
          'Voice Triage',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// --- Reusable Widgets ---
enum CardType { monitoring, action }

class UnifiedCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  final CardType cardType;
  final bool? isLoading;
  final List<Widget>? dataWidgets;
  final String? buttonText;

  const UnifiedCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    required this.cardType,
    this.isLoading,
    this.dataWidgets,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = cardType == CardType.action
        ? ChiguruTheme.terracottaAccent
        : ChiguruTheme.emeraldPrimary;

    return ChiguruClayCard(
      margin: EdgeInsets.zero,
      radius: 24,
      padding: const EdgeInsets.all(20.0),
      tint: accent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: ChiguruClay.insetWellDecoration(
                  context,
                  radius: 14,
                  tint: accent,
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ChiguruTheme.inkPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: ChiguruTheme.inkSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          _buildContent(theme),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    switch (cardType) {
      case CardType.monitoring:
        if (isLoading == true) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
          );
        }
        if (dataWidgets == null || dataWidgets!.isEmpty) {
          return const Text(
            'No data available at the moment.',
            style: TextStyle(
              color: ChiguruTheme.inkSecondary,
              fontStyle: FontStyle.italic,
            ),
          );
        }
        return Wrap(spacing: 8.0, runSpacing: 8.0, children: dataWidgets!);

      case CardType.action:
        return ChiguruClayButton(
          label: buttonText ?? 'Action',
          color: ChiguruTheme.emeraldPrimary,
          expanded: true,
          onPressed: onTap,
        );
    }
  }
}

class DataChip extends StatelessWidget {
  final String label;
  final String value;

  const DataChip({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: ChiguruClay.insetWellDecoration(
        context,
        radius: 999,
        tint: ChiguruTheme.emeraldPrimary,
      ),
      child: RichText(
        text: TextSpan(
          children: <TextSpan>[
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontSize: 12.5,
                color: ChiguruTheme.inkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: ChiguruTheme.emeraldPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
