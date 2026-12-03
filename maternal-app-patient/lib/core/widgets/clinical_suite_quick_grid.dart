import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/anemia_screener/presentation/screens/anemia_screener_screen.dart';
import 'package:chiguru_app_interface/features/blood_loss_screener/presentation/screens/blood_loss_screener_screen.dart';
import 'package:chiguru_app_interface/features/camera_ppg/presentation/screens/camera_ppg_screen.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/demo_hub/presentation/screens/judge_demo_control_screen.dart';
import 'package:chiguru_app_interface/features/digital_twin/presentation/screens/digital_twin_detail_screen.dart';
import 'package:chiguru_app_interface/features/doppler_nst/presentation/screens/doppler_nst_screen.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/screens/fetal_womb_twin_screen.dart';
import 'package:chiguru_app_interface/features/kick_contraction/presentation/screens/kick_contraction_screen.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/presentation/screens/metabolic_tracker_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/presentation/screens/postnatal_vision_screener_screen.dart';
import 'package:chiguru_app_interface/features/pph_shock/presentation/screens/pph_shock_monitor_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:flutter/material.dart';

/// Quick-access grid for all 12 Chiguru AI Clinical Suite tools, shown on
/// both Mother Dashboard and ASHA Cohort Screen for 1-tap navigation.
class ClinicalSuiteQuickGrid extends StatelessWidget {
  const ClinicalSuiteQuickGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_SuiteToolItem>[
      _SuiteToolItem(
        title: 'Digital Twin',
        subtitle: '72h Risk',
        icon: Icons.hub_outlined,
        color: const Color(0xFF0F766E),
        onTap: () => _push(context, const DigitalTwinDetailScreen()),
      ),
      _SuiteToolItem(
        title: '4D Womb Twin',
        subtitle: '3D & Biometry',
        icon: Icons.view_in_ar_rounded,
        color: const Color(0xFF0E7490),
        onTap: () => _push(context, const FetalWombTwinScreen()),
      ),
      _SuiteToolItem(
        title: 'Voice Triage',
        subtitle: 'KN / HI / EN',
        icon: Icons.mic_none_rounded,
        color: const Color(0xFF0284C7),
        onTap: () => showVoiceTriageSheet(context),
      ),
      _SuiteToolItem(
        title: 'Anemia CV',
        subtitle: 'Hb Screener',
        icon: Icons.visibility_outlined,
        color: const Color(0xFFDC2626),
        onTap: () => _push(context, const AnemiaScreenerScreen()),
      ),
      _SuiteToolItem(
        title: 'Finger PPG',
        subtitle: 'HR / SpO2',
        icon: Icons.fingerprint_rounded,
        color: const Color(0xFFE11D48),
        onTap: () => _push(context, const CameraPpgScreen()),
      ),
      _SuiteToolItem(
        title: 'Doppler NST',
        subtitle: 'FHR & STV',
        icon: Icons.graphic_eq_rounded,
        color: const Color(0xFF7C3AED),
        onTap: () => _push(context, const DopplerNstScreen()),
      ),
      _SuiteToolItem(
        title: 'Kick & Labor',
        subtitle: 'Contractions',
        icon: Icons.child_friendly_outlined,
        color: const Color(0xFF9333EA),
        onTap: () => _push(context, const KickContractionScreen()),
      ),
      _SuiteToolItem(
        title: 'PPH & Pad Loss',
        subtitle: 'Shock / mL',
        icon: Icons.bloodtype_outlined,
        color: const Color(0xFFB91C1C),
        onTap: () => _showPphPicker(context),
      ),
      _SuiteToolItem(
        title: 'Cuffless PTT',
        subtitle: 'Pulse BP',
        icon: Icons.monitor_heart_outlined,
        color: const Color(0xFF2563EB),
        onTap: () => _push(context, const CufflessPttScreen()),
      ),
      _SuiteToolItem(
        title: 'Jaundice & Wound',
        subtitle: 'Postnatal CV',
        icon: Icons.healing_outlined,
        color: const Color(0xFFD97706),
        onTap: () => _push(context, const PostnatalVisionScreenerScreen()),
      ),
      _SuiteToolItem(
        title: 'DIPSI & Thyroid',
        subtitle: 'GDM / TSH',
        icon: Icons.science_outlined,
        color: const Color(0xFF059669),
        onTap: () => _push(context, const MetabolicTrackerScreen()),
      ),
      _SuiteToolItem(
        title: 'RCH & 108 Slip',
        subtitle: 'Ambulance',
        icon: Icons.local_hospital_outlined,
        color: const Color(0xFFEA580C),
        onTap: () => _push(context, const ReferralTrackerScreen()),
      ),
      _SuiteToolItem(
        title: 'Demo & ESP32',
        subtitle: 'Live Hardware',
        icon: Icons.developer_board_rounded,
        color: const Color(0xFF334155),
        onTap: () => _push(context, const JudgeDemoControlScreen()),
      ),
      _SuiteToolItem(
        title: 'Live Sensor',
        subtitle: 'FSR + ECG',
        icon: Icons.sensors_rounded,
        color: const Color(0xFF0D6E52),
        onTap: () => _push(context, const MaternalMonitoringScreen()),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.tealAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppColors.tealAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Chiguru AI Clinical Suite',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Text(
                '14 Tools',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.blueGrey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.08,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return ChiguruClayCard(
                radius: 18,
                padding: const EdgeInsets.all(8),
                tint: item.color,
                onTap: item.onTap,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: ChiguruClay.insetWellDecoration(
                        context,
                        radius: 10,
                        tint: item.color,
                      ),
                      child: Icon(item.icon, size: 19, color: item.color),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  static void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  static void _showPphPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Postpartum Hemorrhage (PPH) Suite',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.favorite_border, color: Colors.red),
                title: const Text('PPH Compensatory Reserve Monitor'),
                subtitle: const Text('Shock index & occult vasoconstriction'),
                onTap: () {
                  Navigator.pop(ctx);
                  _push(context, const PphShockMonitorScreen());
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.water_drop_outlined, color: Colors.red),
                title: const Text('Gravimetric Pad Blood Loss Screener'),
                subtitle: const Text('Calibrated 24h mL & lochia staging'),
                onTap: () {
                  Navigator.pop(ctx);
                  _push(context, const BloodLossScreenerScreen());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuiteToolItem {
  const _SuiteToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
