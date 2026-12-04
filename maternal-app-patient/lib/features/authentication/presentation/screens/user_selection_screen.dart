import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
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
            district: 'chiguru',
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Chiguru Account'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
              );
            },
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Sign Up / OTP'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'No ${_selectedRole == ChiguruUserRole.ashaWorker ? 'ASHA Worker' : 'Mother'} accounts found.',
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const RoleSelectionScreen()),
                                );
                              },
                              child: const Text('Create New Account'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final u = _users[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: (u.avatarPath != null &&
                                      u.avatarPath!.isNotEmpty)
                                  ? AssetImage(u.avatarPath!)
                                  : null,
                              child: (u.avatarPath == null ||
                                      u.avatarPath!.isEmpty)
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            title: Text(u.fullName),
                            subtitle: Text(u.phoneNumber ?? 'No phone'),
                            trailing:
                                const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                            onTap: () => _selectUser(u),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
