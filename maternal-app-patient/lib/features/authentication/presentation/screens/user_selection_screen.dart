import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/role_selection_screen.dart';
import 'package:chiguru_app_interface/features/shell/presentation/screens/patient_shell_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Quick profile switcher for Mothers (`patient`) and ASHA / Middle Health
/// Workers (`asha_worker`), with navigation to full onboarding/OTP login.
class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  State<UserSelectionScreen> createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {
  bool _isLoading = true;
  ChiguruUserRole _selectedRole = ChiguruUserRole.patient;
  List<MaternalProfile> _users = [];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      setState(() {
        _users = [
          MaternalProfile(
            id: _selectedRole == ChiguruUserRole.ashaWorker
                ? 'demo_asha_01'
                : 'demo_mother_01',
            role: _selectedRole,
            fullName: _selectedRole == ChiguruUserRole.ashaWorker
                ? 'Kavitha (ASHA Worker Demo)'
                : 'Lakshmi (Mother Demo)',
            phoneNumber: '+919876543210',
            district: 'malnad',
          ),
        ];
        _isLoading = false;
      });
      return;
    }

    try {
      final response = await client
          .from(ChiguruSchema.profilesTable)
          .select()
          .eq('role', _selectedRole.dbValue);

      setState(() {
        _users = List<Map<String, dynamic>>.from(response)
            .map(MaternalProfile.fromJson)
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching users: $e')),
        );
      }
    }
  }

  Future<void> _selectUser(MaternalProfile profile) async {
    await LocalAuthService.login(
      profile.id,
      role: profile.role,
      fullName: profile.fullName,
      district: profile.district,
    );
    await FirebaseSyncService.instance.registerDeviceToken(
      userId: profile.id,
      role: profile.role.dbValue,
      district: profile.district,
    );
    if (!mounted) return;
    final nextScreen = profile.role == ChiguruUserRole.ashaWorker
        ? const AshaCohortScreen()
        : const PatientShellScreen();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => nextScreen),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = ChiguruClay.isDark(context);

    return ChiguruClayScaffold(
      appBar: AppBar(
        title: const Text('Select Chiguru Account'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                );
              },
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Sign Up / OTP'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: ChiguruClayCard(
              radius: 20,
              padding: const EdgeInsets.all(6),
              child: SegmentedButton<ChiguruUserRole>(
                segments: const [
                  ButtonSegment(
                    value: ChiguruUserRole.patient,
                    label: Text('Mother'),
                    icon: Icon(Icons.pregnant_woman_rounded),
                  ),
                  ButtonSegment(
                    value: ChiguruUserRole.ashaWorker,
                    label: Text('ASHA Worker'),
                    icon: Icon(Icons.volunteer_activism_rounded),
                  ),
                ],
                selected: {_selectedRole},
                onSelectionChanged: (selection) {
                  setState(() => _selectedRole = selection.first);
                  _fetchUsers();
                },
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: ChiguruClayCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'No ${_selectedRole == ChiguruUserRole.ashaWorker ? 'ASHA Worker' : 'Mother'} accounts found.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ChiguruClayButton(
                                  label: 'Create New Account',
                                  icon: Icons.person_add_rounded,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const RoleSelectionScreen()),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _users.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final u = _users[index];
                          final accent = u.role == ChiguruUserRole.ashaWorker
                              ? ChiguruTheme.terracottaAccent
                              : ChiguruTheme.emeraldPrimary;
                          return ChiguruClayCard(
                            radius: 22,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            tint: accent,
                            onTap: () => _selectUser(u),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: ChiguruClay.insetWellDecoration(
                                    context,
                                    radius: 16,
                                    tint: accent,
                                  ),
                                  child: (u.avatarPath != null &&
                                          u.avatarPath!.isNotEmpty)
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: Image.asset(
                                            u.avatarPath!,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Icon(Icons.person_rounded, color: accent),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u.fullName,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: dark
                                              ? Colors.white
                                              : ChiguruTheme.inkPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        u.phoneNumber ?? 'No phone',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: dark
                                              ? Colors.white
                                                  .withValues(alpha: 0.7)
                                              : ChiguruTheme.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: accent,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
