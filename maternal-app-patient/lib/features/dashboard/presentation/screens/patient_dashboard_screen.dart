import 'package:chiguru_app_interface/core/widgets/clinical_suite_quick_grid.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/screens/fetal_womb_twin_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/vitals_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/baby_position_screen.dart';
import 'package:chiguru_app_interface/features/dashboard/presentation/widgets/fetal_health_analysis_card.dart';
import 'package:chiguru_app_interface/features/digital_twin/presentation/widgets/digital_twin_dashboard_card.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/presentation/screens/metabolic_tracker_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/screens/home_screen.dart' as medmesh_app;

class PatientDashboardScreen extends StatelessWidget {
  const PatientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/logo-icons/logo.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Real-Time Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.colorScheme.primary,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            Text(
              'Overview',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            const FetalHealthAnalysisCard(),
            const SizedBox(height: 16),
            const DigitalTwinDashboardCard(),
            const SizedBox(height: 16),
            UnifiedCard(
              title: 'Malnad 108 Referral & RCH Slip',
              description:
                  'Live ambulance ETA with Agumbe/Tunga monsoon hazards, doctor transfer orders, and official RCH handover slip.',
              icon: Icons.airport_shuttle_rounded,
              buttonText: 'Track 108 & RCH Slip',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReferralTrackerScreen(),
                  ),
                );
              },
              cardType: CardType.action,
            ),
            const SizedBox(height: 16),
            UnifiedCard(
              title: 'DIPSI GDM & Thyroid Tracker',
              description:
                  'Track fasting (<95) & 2h postprandial (<120 mg/dL) glucose, TSH, and Malnad low-GI ragi/millet meal plans.',
              icon: Icons.water_drop_rounded,
              buttonText: 'Open Metabolic Tracker',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MetabolicTrackerScreen(),
                  ),
                );
              },
              cardType: CardType.action,
            ),
            const SizedBox(height: 16),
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const medmesh_app.HomeScreen(),
                  ),
                );
              },
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 16),
            UnifiedCard(
              title: 'Continuous Monitoring (IoT + AI)',
              description:
                  'Track your real-time heart rate, blood pressure, and temperature to ensure maternal stability.',
              icon: Icons.monitor_heart_outlined,
              isLoading: false, // TODO: Connect to MonitoringBloc
              dataWidgets: const [
                DataChip(label: 'Blood Pressure', value: '-- mmHg'),
                DataChip(label: 'Heart Rate', value: '-- bpm'),
              ],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MultiSensorScreen(),
                  ),
                );
              },
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 16),
            UnifiedCard(
              title: 'Fetal Monitoring',
              description:
                  'Keep a close watch on the baby\'s heart rate and movement activity metrics.',
              icon: Icons.child_care_outlined,
              isLoading: false, // TODO: Connect to MonitoringBloc
              dataWidgets: const [DataChip(label: 'FHR', value: '-- bpm')],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MultiSensorScreen(),
                  ),
                );
              },
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 16),
            UnifiedCard(
              title: 'Baby Position Detection',
              description:
                  'Analyze ultrasound or physical scan data to determine the current orientation and head position of the baby.',
              icon: Icons.flip_camera_ios_outlined,
              buttonText: 'Classify Head Position',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BabyHeadClassifier()),
                );
              },
              cardType: CardType.action,
            ),
            const SizedBox(height: 24),

            UnifiedCard(
              title: 'Baby Anomaly Detection',
              description:
                  'Analyze ultrasound or physical scan data to determine the current orientation and head position of the baby.',
              icon: Icons.flip_camera_ios_outlined,
              buttonText: 'Classify Anomaly',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VitalsAnomalyScreen()),
                );
              },
              cardType: CardType.action,
            ),
            const SizedBox(height: 24),
            UnifiedCard(
              title: 'Live Maternal Sensor (FSR + ECG)',
              description:
                  'Connect to FSR-Monitor Wi-Fi (192.168.4.1) for real-time AD8232 ECG BPM and single-zone abdominal FSR pressure.',
              icon: Icons.sensors_rounded,
              buttonText: 'Open Live Sensor',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MaternalMonitoringScreen(),
                  ),
                );
              },
              cardType: CardType.monitoring,
            ),
            const SizedBox(height: 16),
            UnifiedCard(
              title: '4D Fetal & Womb Digital Twin',
              description:
                  'Interactive 3D womb & fetus reconstruction with trimester time-travel and placental perfusion simulation.',
              icon: Icons.view_in_ar_rounded,
              buttonText: 'Open 4D Womb Twin',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FetalWombTwinScreen(),
                  ),
                );
              },
              cardType: CardType.action,
            ),
            const SizedBox(height: 24),
            const ClinicalSuiteQuickGrid(),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'voice_triage_dashboard_fab',
        onPressed: () => showVoiceTriageSheet(context),
        icon: const Icon(Icons.mic_rounded),
        label: const Text('Voice Triage'),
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

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.secondary.withOpacity(0.2)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: theme.colorScheme.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              _buildContent(theme),
            ],
          ),
        ),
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
              color: Colors.black38,
              fontStyle: FontStyle.italic,
            ),
          );
        }
        return Wrap(spacing: 8.0, runSpacing: 8.0, children: dataWidgets!);

      case CardType.action:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              buttonText ?? 'Action',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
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
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withOpacity(0.1),
        border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodyMedium?.copyWith(
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          children: <TextSpan>[
            TextSpan(
              text: '$label: ',
              style: TextStyle(color: Colors.black87.withOpacity(0.7)),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
