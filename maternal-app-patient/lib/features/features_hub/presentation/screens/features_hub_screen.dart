import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/profile/presentation/screens/patient_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chiguru_app_interface/features/health_tools/presentation/screens/due_date_screen.dart';
import 'package:chiguru_app_interface/features/health_tools/presentation/screens/vaccination_screen.dart';
import 'package:chiguru_app_interface/features/support/presentation/screens/chatbot_screen.dart';
import 'package:chiguru_app_interface/features/support/presentation/screens/sos_screen.dart';
import 'package:chiguru_app_interface/features/support/presentation/screens/hosp_list.dart';
import 'package:chiguru_app_interface/features/prescription/presentation/screens/prescription_home_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';

import 'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart' as vitals_anomaly;
import 'package:chiguru_app_interface/features/subjective_vitals/features/daily_checkin_screen.dart' as subjective_vitals;
import 'package:chiguru_app_interface/features/postnatal_recovery/screens/main_shell.dart' as postnatal_recovery;
import 'package:chiguru_app_interface/features/aura/screens/main_shell.dart' as aura_shell;
import 'package:chiguru_app_interface/features/food_nutrition/presentation/screens/plate_scanner_screen.dart' as food_scanner;
import 'package:chiguru_app_interface/features/food_nutrition/presentation/state/food_tracker_notifier.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/screens/home_screen.dart' as medmesh_app;
import 'package:chiguru_app_interface/features/anemia_screener/presentation/screens/anemia_screener_screen.dart';
import 'package:chiguru_app_interface/features/camera_ppg/presentation/screens/camera_ppg_screen.dart';
import 'package:chiguru_app_interface/features/doppler_nst/presentation/screens/doppler_nst_screen.dart';
import 'package:chiguru_app_interface/features/kick_contraction/presentation/screens/kick_contraction_screen.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/pph_shock/presentation/screens/pph_shock_monitor_screen.dart';
import 'package:chiguru_app_interface/features/blood_loss_screener/presentation/screens/blood_loss_screener_screen.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/presentation/screens/metabolic_tracker_screen.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/presentation/screens/postnatal_vision_screener_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/demo_hub/presentation/screens/judge_demo_control_screen.dart';

class FeaturesHubScreen extends StatelessWidget {
  const FeaturesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'dashboard'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded, size: 28),
            tooltip: 'Change Language',
            onPressed: () {
              _showLanguagePicker(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 28),
            tooltip: 'Manage Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PatientProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background Gradients for Premium Feel
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF38BDF8),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scaleXY(begin: 1, end: 1.2, duration: 4.seconds, curve: Curves.easeInOut)
             .blurXY(begin: 100, end: 120),
          ),
          
          ListView(
            padding: const EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              top: 16.0,
              bottom: 120.0,
            ),
            children: [
              const AshaCohortBanner(),
              Text(
                'welcome'.tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary.withValues(alpha: 0.7),
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2),
              
              const SizedBox(height: 24),
              
              // Core Intelligence Suite
              _SectionHeader(title: 'Intelligence & Network'),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 0.85,
                children: [
                  _FeatureTile(
                    title: 'vitals_anomaly'.tr(),
                    subtitle: 'offline_ml'.tr(),
                    icon: Icons.auto_graph_rounded,
                    color: Colors.purple.shade400,
                    delay: 100,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const vitals_anomaly.VitalsAnomalyScreen()));
                    },
                  ),
                  _FeatureTile(
                    title: 'medmesh_network'.tr(),
                    subtitle: 'offline_ble'.tr(),
                    icon: Icons.wifi_tethering,
                    color: Colors.blue.shade400,
                    delay: 200,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const medmesh_app.HomeScreen()));
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Clinical Monitoring
              _SectionHeader(title: 'Clinical Suite'),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 0.85,
                children: [
                  _FeatureTile(
                    title: 'subjective_vitals'.tr(),
                    subtitle: 'daily_checkin'.tr(),
                    icon: Icons.monitor_heart_outlined,
                    color: Colors.red.shade400,
                    delay: 300,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const subjective_vitals.DailyCheckinScreen()));
                    },
                  ),
                  _FeatureTile(
                    title: 'aura_postnatal'.tr(),
                    subtitle: 'epds_tracker'.tr(),
                    icon: Icons.psychology_outlined,
                    color: Colors.deepPurple.shade400,
                    delay: 400,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const aura_shell.AuraMainScreen(openEpdsFirst: true),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'postnatal_recovery'.tr(),
                    subtitle: 'recovery_tracker'.tr(),
                    icon: Icons.spa_outlined,
                    color: Colors.green.shade400,
                    delay: 500,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const postnatal_recovery.PostnatalRecoveryMainScreen()));
                    },
                  ),
                  _FeatureTile(
                    title: 'food_nutrition'.tr(),
                    subtitle: 'ai_diet'.tr(),
                    icon: Icons.restaurant_outlined,
                    color: Colors.orange.shade400,
                    delay: 600,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => food_scanner.PlateScannerScreen(
                            onPlateLogged: (nutrients) {
                              FoodTrackerNotifier.instance
                                  .logPlateNutrients(nutrients);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Anemia CV',
                    subtitle: 'Eye / Nail Hb',
                    icon: Icons.bloodtype_outlined,
                    color: Colors.redAccent,
                    delay: 650,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AnemiaScreenerScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Camera PPG',
                    subtitle: 'Phone Vitals',
                    icon: Icons.favorite_border_rounded,
                    color: Colors.pink.shade400,
                    delay: 680,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CameraPpgScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Doppler NST',
                    subtitle: 'Fetal Strip',
                    icon: Icons.graphic_eq_rounded,
                    color: Colors.pinkAccent,
                    delay: 700,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DopplerNstScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Kick & Labor',
                    subtitle: 'TCN Monitor',
                    icon: Icons.child_friendly_rounded,
                    color: Colors.deepPurple,
                    delay: 720,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KickContractionScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Cuffless PTT',
                    subtitle: 'ECG+PPG BP',
                    icon: Icons.timeline_rounded,
                    color: Colors.blueAccent,
                    delay: 740,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CufflessPttScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'PPH Shock',
                    subtitle: 'Reserve Monitor',
                    icon: Icons.emergency_share_rounded,
                    color: Colors.red.shade700,
                    delay: 760,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PphShockMonitorScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Blood Loss',
                    subtitle: 'Pad mL CV',
                    icon: Icons.opacity_rounded,
                    color: Colors.pinkAccent,
                    delay: 780,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BloodLossScreenerScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Postnatal CV',
                    subtitle: 'Jaundice / Scar',
                    icon: Icons.child_care_rounded,
                    color: Colors.amber.shade700,
                    delay: 800,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const PostnatalVisionScreenerScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'DIPSI GDM',
                    subtitle: 'Glucose & TSH',
                    icon: Icons.water_drop_rounded,
                    color: Colors.teal.shade600,
                    delay: 820,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MetabolicTrackerScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: '108 Referral',
                    subtitle: 'Monsoon & RCH',
                    icon: Icons.airport_shuttle_rounded,
                    color: Colors.indigo.shade600,
                    delay: 840,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReferralTrackerScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    title: 'Demo Control',
                    subtitle: 'ESP32 & Sync',
                    icon: Icons.hub_rounded,
                    color: Colors.indigo,
                    delay: 820,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const JudgeDemoControlScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Essential Tools
              _SectionHeader(title: 'Essential Tools'),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 0.85,
                children: [
                  _FeatureTile(
                    title: 'Due Date',
                    subtitle: 'Calculator',
                    icon: Icons.calendar_month_rounded,
                    color: Colors.teal.shade400,
                    delay: 700,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => DueDateCalculator()));
                    },
                  ),
                  _FeatureTile(
                    title: 'Vaccinations',
                    subtitle: 'Tracker',
                    icon: Icons.vaccines_rounded,
                    color: Colors.cyan.shade400,
                    delay: 800,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => VaccinationPage()));
                    },
                  ),
                  _FeatureTile(
                    title: 'Bed Finder',
                    subtitle: 'Hospitals',
                    icon: Icons.local_hospital_rounded,
                    color: Colors.indigo.shade400,
                    delay: 900,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => HospitalMapPage()));
                    },
                  ),
                  _FeatureTile(
                    title: 'Prescriptions',
                    subtitle: 'Scanner',
                    icon: Icons.document_scanner_rounded,
                    color: Colors.blueGrey.shade400,
                    delay: 1000,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => PrescriptionHomeScreen()));
                    },
                  ),
                  _FeatureTile(
                    title: 'Live Sensor',
                    subtitle: 'FSR + ECG',
                    icon: Icons.sensors_rounded,
                    color: Colors.teal.shade600,
                    delay: 1100,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MaternalMonitoringScreen()));
                    },
                  ),
                ],
              ),
            ],
          ),
          
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: _FloatingActionButton(
                      icon: Icons.sos_rounded,
                      label: 'Emergency SOS',
                      color: Colors.red.shade400,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Sos()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _FloatingActionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Ask AI',
                      color: theme.colorScheme.primary,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MedicalChatbotPage(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 1.0),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Language',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('English'),
                onTap: () {
                  context.setLocale(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('हिन्दी (Hindi)'),
                onTap: () {
                  context.setLocale(const Locale('hi'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('ಕನ್ನಡ (Kannada)'),
                onTap: () {
                  context.setLocale(const Locale('kn'));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1);
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 32,
                color: color,
              ),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms, delay: delay.ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class _FloatingActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FloatingActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
