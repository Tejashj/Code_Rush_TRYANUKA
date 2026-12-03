import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_suite_quick_grid.dart';
import 'package:chiguru_app_interface/core/services/asha_cohort_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/anemia_screener/presentation/screens/anemia_screener_screen.dart';
import 'package:chiguru_app_interface/features/demo_hub/presentation/screens/judge_demo_control_screen.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/presentation/screens/postnatal_vision_screener_screen.dart';
import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_field_visit_screen.dart';
import 'package:chiguru_app_interface/features/referral_tracker/presentation/screens/referral_tracker_screen.dart';
import 'package:chiguru_app_interface/features/shell/presentation/screens/patient_shell_screen.dart';
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Displays the cohort of mothers assigned to the logged-in ASHA / Middle
/// Health Worker, fetched from Supabase and cached offline in Sqflite/Web.
class AshaCohortScreen extends StatefulWidget {
  final bool popOnSelect;

  const AshaCohortScreen({super.key, this.popOnSelect = false});

  @override
  State<AshaCohortScreen> createState() => _AshaCohortScreenState();
}

class _AshaCohortScreenState extends State<AshaCohortScreen> {
  bool _isLoading = true;
  List<MaternalProfile> _mothers = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCohort();
  }

  Future<void> _loadCohort() async {
    setState(() => _isLoading = true);
    final ashaId = LocalAuthService.currentUserId ?? 'asha_default';
    final mothers = await AshaCohortService.instance.fetchAssignedMothers(ashaId);
    if (!mounted) return;
    setState(() {
      _mothers = mothers;
      _isLoading = false;
    });
  }

  Future<void> _selectMother(MaternalProfile mother) async {
    await LocalAuthService.setActiveCohortPatient(mother);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Active mother switched to ${mother.fullName}'),
        backgroundColor: AppColors.tealAccent,
      ),
    );
    if (widget.popOnSelect && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(mother);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PatientShellScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeId = LocalAuthService.effectivePatientId;
    final filtered = _mothers.where((m) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return m.fullName.toLowerCase().contains(q) ||
          (m.phoneNumber ?? '').toLowerCase().contains(q) ||
          (m.district ?? '').toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assigned Mothers Cohort',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.hub_rounded),
            tooltip: 'Live Hardware & Demo Control',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const JudgeDemoControlScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bloodtype_outlined),
            tooltip: 'Anemia Screener',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnemiaScreenerScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.child_care_rounded),
            tooltip: 'Postnatal Vision Screener',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const PostnatalVisionScreenerScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.assignment_add),
            tooltip: 'Log Household Visit & Sync Queue',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AshaFieldVisitScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.airport_shuttle_rounded),
            tooltip: '108 Referral & RCH Tracker',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ReferralTrackerScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sync Cohort',
            onPressed: _loadCohort,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.volunteer_activism_rounded,
                    color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ASHA Worker: ${LocalAuthService.currentUserName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Select a mother to log vitals, food scans, EPDS, or check-ins on her behalf.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search mother by name, phone, or village...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.people_outline_rounded,
                                  size: 56, color: AppColors.textSecondary),
                              const SizedBox(height: 12),
                              const Text(
                                'No assigned mothers cached or synced yet.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadCohort,
                                icon: const Icon(Icons.sync_rounded),
                                label: const Text('Retry Sync'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadCohort,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                          itemCount: filtered.length + 1,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            if (index == filtered.length) {
                              return const ClinicalSuiteQuickGrid();
                            }
                            final m = filtered[index];
                            final isSelected = m.id == activeId;
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.tealAccent
                                      : AppColors.border,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.accentLight,
                                  backgroundImage: (m.avatarPath != null &&
                                          m.avatarPath!.isNotEmpty)
                                      ? AssetImage(m.avatarPath!)
                                      : null,
                                  child: (m.avatarPath == null ||
                                          m.avatarPath!.isEmpty)
                                      ? const Icon(Icons.pregnant_woman_rounded,
                                          color: AppColors.primary)
                                      : null,
                                ),
                                title: Text(
                                  m.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  [
                                    if (m.phoneNumber != null) m.phoneNumber!,
                                    if (m.gestationalWeek != null)
                                      'Week ${m.gestationalWeek}',
                                    if (m.district != null) m.district!,
                                  ].join(' • '),
                                ),
                                trailing: isSelected
                                    ? const Chip(
                                        label: Text('Active',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11)),
                                        backgroundColor: AppColors.tealAccent,
                                      )
                                    : const Icon(Icons.chevron_right_rounded),
                                onTap: () => _selectMother(m),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'voice_triage_asha_fab',
        onPressed: () => showVoiceTriageSheet(context),
        icon: const Icon(Icons.mic_rounded),
        label: const Text('Voice Triage'),
      ),
    );
  }
}
