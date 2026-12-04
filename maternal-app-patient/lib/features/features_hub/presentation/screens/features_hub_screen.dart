import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/anemia_screener/presentation/screens/anemia_screener_screen.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/aura/screens/main_shell.dart'
    as aura_shell;
import 'package:chiguru_app_interface/features/blood_loss_screener/presentation/screens/blood_loss_screener_screen.dart';
import 'package:chiguru_app_interface/features/camera_ppg/presentation/screens/camera_ppg_screen.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/demo_hub/presentation/screens/judge_demo_control_screen.dart';
import 'package:chiguru_app_interface/features/doppler_nst/presentation/screens/doppler_nst_screen.dart';
import 'package:chiguru_app_interface/features/food_nutrition/presentation/screens/plate_scanner_screen.dart'
    as food_scanner;
import 'package:chiguru_app_interface/features/food_nutrition/presentation/state/food_tracker_notifier.dart';
import 'package:chiguru_app_interface/features/health_tools/presentation/screens/due_date_screen.dart';
import 'package:chiguru_app_interface/features/health_tools/presentation/screens/vaccination_screen.dart';
import 'package:chiguru_app_interface/features/kick_contraction/presentation/screens/kick_contraction_screen.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/screens/home_screen.dart'
    as medmesh_app;
import 'package:chiguru_app_interface/features/metabolic_tracker/presentation/screens/metabolic_tracker_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/screens/main_shell.dart'
    as postnatal_recovery;
import 'package:chiguru_app_interface/features/postnatal_vision/presentation/screens/postnatal_vision_screener_screen.dart';
import 'package:chiguru_app_interface/features/pph_shock/presentation/screens/pph_shock_monitor_screen.dart';
import 'package:chiguru_app_interface/features/prescription/presentation/screens/prescription_home_screen.dart';
import 'package:chiguru_app_interface/features/profile/presentation/screens/patient_profile_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/features/daily_checkin_screen.dart'
    as subjective_vitals;
import 'package:chiguru_app_interface/features/support/presentation/screens/chatbot_screen.dart';
import 'package:chiguru_app_interface/features/support/presentation/screens/hosp_list.dart';
import 'package:chiguru_app_interface/features/support/presentation/screens/sos_screen.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart'
    as vitals_anomaly;
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum _HubCategory {
  all('All'),
  sensors('Vitals & Sensors'),
  aiScreeners('AI Screeners'),
  maternal('Maternal & Postnatal'),
  careTools('Care & Tools');

  const _HubCategory(this.label);
  final String label;
}

class FeaturesHubScreen extends StatefulWidget {
  const FeaturesHubScreen({super.key});

  @override
  State<FeaturesHubScreen> createState() => _FeaturesHubScreenState();
}

class _FeaturesHubScreenState extends State<FeaturesHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  _HubCategory _selectedCategory = _HubCategory.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_HubFeatureItem> _buildCatalog(BuildContext context) {
    return [
      // --- Vitals & Sensors ---
      _HubFeatureItem(
        title: 'Live Sensor',
        subtitle: 'FSR + ECG',
        icon: Icons.sensors_rounded,
        color: ChiguruTheme.emeraldPrimary,
        category: _HubCategory.sensors,
        badge: 'LIVE',
        onTap: () => _push(context, const MaternalMonitoringScreen()),
      ),
      _HubFeatureItem(
        title: 'vitals_anomaly'.tr(),
        subtitle: 'offline_ml'.tr(),
        icon: Icons.auto_graph_rounded,
        color: const Color(0xFF7C3AED),
        category: _HubCategory.sensors,
        badge: 'AI',
        onTap: () => _push(context, const vitals_anomaly.VitalsAnomalyScreen()),
      ),
      _HubFeatureItem(
        title: 'Camera PPG',
        subtitle: 'Phone Vitals',
        icon: Icons.favorite_border_rounded,
        color: const Color(0xFFE11D48),
        category: _HubCategory.sensors,
        onTap: () => _push(context, const CameraPpgScreen()),
      ),
      _HubFeatureItem(
        title: 'Cuffless PTT',
        subtitle: 'ECG + PPG BP',
        icon: Icons.timeline_rounded,
        color: const Color(0xFF2563EB),
        category: _HubCategory.sensors,
        onTap: () => _push(context, const CufflessPttScreen()),
      ),
      _HubFeatureItem(
        title: 'Doppler NST',
        subtitle: 'Fetal Strip',
        icon: Icons.graphic_eq_rounded,
        color: const Color(0xFFDB2777),
        category: _HubCategory.sensors,
        onTap: () => _push(context, const DopplerNstScreen()),
      ),
      _HubFeatureItem(
        title: 'Kick & Labor',
        subtitle: 'TCN Monitor',
        icon: Icons.child_friendly_rounded,
        color: const Color(0xFF9333EA),
        category: _HubCategory.sensors,
        onTap: () => _push(context, const KickContractionScreen()),
      ),
      _HubFeatureItem(
        title: 'medmesh_network'.tr(),
        subtitle: 'offline_ble'.tr(),
        icon: Icons.wifi_tethering_rounded,
        color: const Color(0xFF0284C7),
        category: _HubCategory.sensors,
        badge: 'P2P',
        onTap: () => _push(context, const medmesh_app.HomeScreen()),
      ),

      // --- AI Screeners ---
      _HubFeatureItem(
        title: 'Anemia CV',
        subtitle: 'Eye / Nail Hb',
        icon: Icons.visibility_outlined,
        color: ChiguruTheme.riskCriticalP0,
        category: _HubCategory.aiScreeners,
        badge: 'AI',
        onTap: () => _push(context, const AnemiaScreenerScreen()),
      ),
      _HubFeatureItem(
        title: 'PPH Shock',
        subtitle: 'Reserve Monitor',
        icon: Icons.emergency_share_rounded,
        color: const Color(0xFFB91C1C),
        category: _HubCategory.aiScreeners,
        onTap: () => _push(context, const PphShockMonitorScreen()),
      ),
      _HubFeatureItem(
        title: 'Blood Loss',
        subtitle: 'Pad mL CV',
        icon: Icons.opacity_rounded,
        color: const Color(0xFFBE185D),
        category: _HubCategory.aiScreeners,
        onTap: () => _push(context, const BloodLossScreenerScreen()),
      ),
      _HubFeatureItem(
        title: 'Postnatal CV',
        subtitle: 'Jaundice / Scar',
        icon: Icons.child_care_rounded,
        color: const Color(0xFFD97706),
        category: _HubCategory.aiScreeners,
        onTap: () => _push(context, const PostnatalVisionScreenerScreen()),
      ),
      _HubFeatureItem(
        title: 'food_nutrition'.tr(),
        subtitle: 'ai_diet'.tr(),
        icon: Icons.restaurant_outlined,
        color: ChiguruTheme.terracottaAccent,
        category: _HubCategory.aiScreeners,
        badge: 'AI',
        onTap: () => _push(
          context,
          food_scanner.PlateScannerScreen(
            onPlateLogged: (nutrients) {
              FoodTrackerNotifier.instance.logPlateNutrients(nutrients);
            },
          ),
        ),
      ),
      _HubFeatureItem(
        title: 'Prescriptions',
        subtitle: 'OCR & Safety',
        icon: Icons.document_scanner_rounded,
        color: const Color(0xFF475569),
        category: _HubCategory.aiScreeners,
        onTap: () => _push(context, const PrescriptionHomeScreen()),
      ),

      // --- Maternal & Postnatal ---
      _HubFeatureItem(
        title: 'subjective_vitals'.tr(),
        subtitle: 'daily_checkin'.tr(),
        icon: Icons.monitor_heart_outlined,
        color: ChiguruTheme.riskHighP1,
        category: _HubCategory.maternal,
        onTap: () => _push(context, const subjective_vitals.DailyCheckinScreen()),
      ),
      _HubFeatureItem(
        title: 'DIPSI GDM',
        subtitle: 'Glucose & TSH',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF0D9488),
        category: _HubCategory.maternal,
        onTap: () => _push(context, const MetabolicTrackerScreen()),
      ),
      _HubFeatureItem(
        title: 'aura_postnatal'.tr(),
        subtitle: 'epds_tracker'.tr(),
        icon: Icons.psychology_outlined,
        color: const Color(0xFF6D28D9),
        category: _HubCategory.maternal,
        onTap: () => _push(
          context,
          const aura_shell.AuraMainScreen(openEpdsFirst: true),
        ),
      ),
      _HubFeatureItem(
        title: 'postnatal_recovery'.tr(),
        subtitle: 'recovery_tracker'.tr(),
        icon: Icons.spa_outlined,
        color: const Color(0xFF15803D),
        category: _HubCategory.maternal,
        onTap: () => _push(
          context,
          const postnatal_recovery.PostnatalRecoveryMainScreen(),
        ),
      ),

      // --- Care & Tools ---
      _HubFeatureItem(
        title: '108 Referral',
        subtitle: 'Monsoon & RCH',
        icon: Icons.airport_shuttle_rounded,
        color: const Color(0xFF4338CA),
        category: _HubCategory.careTools,
        badge: '108',
        onTap: () => _push(context, const ReferralTrackerScreen()),
      ),
      _HubFeatureItem(
        title: 'Due Date',
        subtitle: 'Calculator',
        icon: Icons.calendar_month_rounded,
        color: const Color(0xFF0F766E),
        category: _HubCategory.careTools,
        onTap: () => _push(context, const DueDateCalculator()),
      ),
      _HubFeatureItem(
        title: 'Vaccinations',
        subtitle: 'Tracker',
        icon: Icons.vaccines_rounded,
        color: const Color(0xFF0891B2),
        category: _HubCategory.careTools,
        onTap: () => _push(context, const VaccinationPage()),
      ),
      _HubFeatureItem(
        title: 'Bed Finder',
        subtitle: 'Hospitals',
        icon: Icons.local_hospital_rounded,
        color: const Color(0xFF4F46E5),
        category: _HubCategory.careTools,
        onTap: () => _push(context, const HospitalMapPage()),
      ),
      _HubFeatureItem(
        title: 'Demo Control',
        subtitle: 'ESP32 & Sync',
        icon: Icons.hub_rounded,
        color: const Color(0xFF3730A3),
        category: _HubCategory.careTools,
        onTap: () => _push(context, const JudgeDemoControlScreen()),
      ),
    ];
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _buildCatalog(context);
    final q = _searchQuery.trim().toLowerCase();
    final filtered = catalog.where((item) {
      final matchesCategory = _selectedCategory == _HubCategory.all ||
          item.category == _selectedCategory;
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();

    final localeCode = context.locale.languageCode.toUpperCase();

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
            Expanded(
              child: Text(
                'dashboard'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 21,
                  color: ChiguruTheme.inkPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ChiguruClayCard(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              tint: ChiguruTheme.emeraldPrimary,
              onTap: () => _showLanguagePicker(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.language_rounded,
                    size: 17,
                    color: ChiguruTheme.emeraldPrimary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    localeCode,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: ChiguruTheme.emeraldPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8, right: 16),
            child: ChiguruClayCard(
              radius: 14,
              padding: const EdgeInsets.all(7),
              tint: ChiguruTheme.terracottaAccent,
              onTap: () => _push(context, const PatientProfileScreen()),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: ChiguruTheme.terracottaAccent,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
            children: [
              const AshaCohortBanner(),
              _HeroWelcomeCard(
                onOpenLiveSensor: () =>
                    _push(context, const MaternalMonitoringScreen()),
                onOpenVoiceTriage: () => showVoiceTriageSheet(context),
              ).animate().fadeIn(duration: 380.ms).slideY(begin: -0.05),
              const SizedBox(height: 16),

              // Search Bar
              ChiguruClayCard(
                radius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: ChiguruTheme.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: 'Search ${catalog.length} maternal & AI tools...',
                    hintStyle: const TextStyle(
                      color: ChiguruTheme.inkSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: ChiguruTheme.emeraldPrimary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: ChiguruTheme.inkSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Category Filter Pills
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _HubCategory.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _HubCategory.values[index];
                    final selected = _selectedCategory == cat;
                    return ChiguruClayCard(
                      radius: 999,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      tint: selected ? ChiguruTheme.emeraldPrimary : null,
                      elevated: selected,
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Center(
                        child: Text(
                          cat == _HubCategory.all
                              ? 'All (${catalog.length})'
                              : cat.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? ChiguruTheme.emeraldPrimary
                                : ChiguruTheme.inkSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              if (filtered.isEmpty)
                ChiguruClayCard(
                  radius: 24,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 38,
                        color: ChiguruTheme.inkSecondary,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No matching tools found',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: ChiguruTheme.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCategory = _HubCategory.all;
                          });
                        },
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                )
              else if (_selectedCategory == _HubCategory.all && q.isEmpty)
                ..._buildGroupedSections(filtered)
              else
                _FeatureGrid(items: filtered),
            ],
          ),

          // Sticky Clay Action Dock (Emergency SOS + Ask AI)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Row(
              children: [
                Expanded(
                  child: ChiguruClayButton(
                    icon: Icons.sos_rounded,
                    label: 'Emergency SOS',
                    color: ChiguruTheme.riskCriticalP0,
                    expanded: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    onPressed: () => _push(context, const Sos()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChiguruClayButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Ask AI',
                    color: ChiguruTheme.emeraldPrimary,
                    expanded: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    onPressed: () =>
                        _push(context, const MedicalChatbotPage()),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.35),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedSections(List<_HubFeatureItem> items) {
    final sections = [
      _HubCategory.sensors,
      _HubCategory.aiScreeners,
      _HubCategory.maternal,
      _HubCategory.careTools,
    ];
    final widgets = <Widget>[];
    for (final cat in sections) {
      final group = items.where((i) => i.category == cat).toList();
      if (group.isEmpty) continue;
      widgets.add(
        ChiguruClaySectionHeader(
          title: cat.label,
          subtitle: '${group.length} tools',
        ),
      );
      widgets.add(const SizedBox(height: 10));
      widgets.add(_FeatureGrid(items: group));
      widgets.add(const SizedBox(height: 22));
    }
    return widgets;
  }

  void _showLanguagePicker(BuildContext context) {
    final current = context.locale.languageCode;
    showModalBottomSheet(
      context: context,
      backgroundColor: ChiguruTheme.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ChiguruTheme.borderLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select Language',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: ChiguruTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _LanguageOptionTile(
                  label: 'English',
                  code: 'EN',
                  selected: current == 'en',
                  onTap: () {
                    context.setLocale(const Locale('en'));
                    Navigator.pop(sheetCtx);
                  },
                ),
                const SizedBox(height: 10),
                _LanguageOptionTile(
                  label: 'हिन्दी (Hindi)',
                  code: 'HI',
                  selected: current == 'hi',
                  onTap: () {
                    context.setLocale(const Locale('hi'));
                    Navigator.pop(sheetCtx);
                  },
                ),
                const SizedBox(height: 10),
                _LanguageOptionTile(
                  label: 'ಕನ್ನಡ (Kannada)',
                  code: 'KN',
                  selected: current == 'kn',
                  onTap: () {
                    context.setLocale(const Locale('kn'));
                    Navigator.pop(sheetCtx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroWelcomeCard extends StatelessWidget {
  const _HeroWelcomeCard({
    required this.onOpenLiveSensor,
    required this.onOpenVoiceTriage,
  });

  final VoidCallback onOpenLiveSensor;
  final VoidCallback onOpenVoiceTriage;

  @override
  Widget build(BuildContext context) {
    final name = LocalAuthService.activePatientName;
    final isAsha = LocalAuthService.isAshaWorker;

    return ChiguruClayCard(
      radius: 26,
      padding: const EdgeInsets.all(18),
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
                      'Hello, $name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ChiguruTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'welcome'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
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
                  vertical: 6,
                ),
                decoration: ChiguruClay.insetWellDecoration(
                  context,
                  radius: 999,
                  tint: isAsha
                      ? ChiguruTheme.terracottaAccent
                      : ChiguruTheme.emeraldPrimary,
                ),
                child: Text(
                  isAsha ? 'ASHA Mode' : 'Mother Care',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isAsha
                        ? ChiguruTheme.terracottaAccent
                        : ChiguruTheme.emeraldPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ChiguruClayButton(
                  icon: Icons.sensors_rounded,
                  label: 'Live Sensor',
                  color: ChiguruTheme.emeraldPrimary,
                  expanded: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  onPressed: onOpenLiveSensor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChiguruClayButton(
                  icon: Icons.mic_rounded,
                  label: 'Voice Triage',
                  color: ChiguruTheme.terracottaAccent,
                  expanded: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  onPressed: onOpenVoiceTriage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.items});

  final List<_HubFeatureItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.06,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return ChiguruClayCard(
          radius: 22,
          padding: const EdgeInsets.all(14),
          tint: item.color,
          onTap: item.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: ChiguruClay.insetWellDecoration(
                      context,
                      radius: 14,
                      tint: item.color,
                    ),
                    child: Icon(item.icon, size: 22, color: item.color),
                  ),
                  if (item.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: ChiguruClay.insetWellDecoration(
                        context,
                        radius: 999,
                        tint: item.color,
                      ),
                      child: Text(
                        item.badge!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: item.color,
                        ),
                      ),
                    )
                  else
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: item.color.withValues(alpha: 0.75),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: ChiguruTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: ChiguruTheme.inkSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChiguruClayCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      tint: selected ? ChiguruTheme.emeraldPrimary : null,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: ChiguruClay.insetWellDecoration(
              context,
              radius: 10,
              tint: selected
                  ? ChiguruTheme.emeraldPrimary
                  : ChiguruTheme.inkSecondary,
            ),
            child: Text(
              code,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: selected
                    ? ChiguruTheme.emeraldPrimary
                    : ChiguruTheme.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ChiguruTheme.inkPrimary,
              ),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              color: ChiguruTheme.emeraldPrimary,
              size: 20,
            ),
        ],
      ),
    );
  }
}

class _HubFeatureItem {
  const _HubFeatureItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.category,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final _HubCategory category;
  final VoidCallback onTap;
  final String? badge;
}
