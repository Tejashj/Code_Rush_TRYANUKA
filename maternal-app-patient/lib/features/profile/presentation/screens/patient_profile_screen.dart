import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_event.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/user_selection_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';



class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String _fullName = '';
  String _phoneNumber = '';
  String _avatarPath = '';
  String _dateOfBirth = 'Not Provided';
  String _weightKg = 'Not recorded';
  String _doctorName = 'Not Assigned';

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = LocalAuthService.effectivePatientId;
      if (userId == null) throw Exception("No user logged in.");

      final client = SupabaseService.clientOrNull;
      if (client == null) {
        _fullName = LocalAuthService.activePatientName;
        _phoneNumber = 'Offline Mode';
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final profileResponse = await client
          .from(ChiguruSchema.profilesTable)
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (profileResponse == null) {
        _fullName = LocalAuthService.activePatientName;
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      _fullName = profileResponse['full_name'] ?? 'Patient';
      _phoneNumber = profileResponse['phone_number'] ?? '';
      _avatarPath = profileResponse['avatar_path'] ?? '';

      try {
        final profileWithExtra = await client
            .from(ChiguruSchema.profilesTable)
            .select('date_of_birth, weight_kg, consulting_doctor_id')
            .eq('id', userId)
            .maybeSingle();

        if (profileWithExtra != null) {
          if (profileWithExtra['date_of_birth'] != null) {
            _dateOfBirth = profileWithExtra['date_of_birth'].toString();
          }
          if (profileWithExtra['weight_kg'] != null) {
            _weightKg = profileWithExtra['weight_kg'].toString();
          }
          if (profileWithExtra['consulting_doctor_id'] != null) {
            final doctorId = profileWithExtra['consulting_doctor_id'] as String;
            if (doctorId.isNotEmpty) {
              final doctorDoc = await client
                  .from(ChiguruSchema.profilesTable)
                  .select('full_name')
                  .eq('id', doctorId)
                  .maybeSingle();

              if (doctorDoc != null) {
                _doctorName = doctorDoc['full_name'] ?? 'Your Provider';
              }
            }
          }
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _showEditProfileSheet() {
    final theme = Theme.of(context);
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: _fullName);
    final weightController = TextEditingController(text: _weightKg == 'Not recorded' ? '' : _weightKg.replaceAll(' kg', ''));
    DateTime? selectedDate;

    try {
      if (_dateOfBirth != 'Not Provided') {
        final parts = _dateOfBirth.split('-');
        if (parts.length == 3) {
          selectedDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        }
      }
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Edit Profile',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _buildInputDecoration(theme, 'Full Name', Icons.person_outline),
                        validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: weightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _buildInputDecoration(theme, 'Weight (in kg)', Icons.monitor_weight_outlined),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime(2000),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: _buildInputDecoration(theme, 'Date of Birth', Icons.cake_outlined),
                          child: Text(
                            selectedDate == null
                                ? 'Select Date'
                                : '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: selectedDate == null ? Colors.grey.shade600 : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            await _saveProfileUpdates(
                              name: nameController.text.trim(),
                              weight: weightController.text.trim(),
                              dob: selectedDate,
                            );
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveProfileUpdates({required String name, required String weight, DateTime? dob}) async {
    try {
      final userId = LocalAuthService.effectivePatientId;
      final client = SupabaseService.clientOrNull;
      if (userId == null || client == null) return;

      Map<String, dynamic> updates = {
        'full_name': name,
        if (weight.isNotEmpty) 'weight_kg': double.tryParse(weight) ?? weight,
      };

      if (dob != null) {
        updates['date_of_birth'] = "${dob.year}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}";
      }

      await client
          .from(ChiguruSchema.profilesTable)
          .update(updates)
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
        );
        _fetchProfileData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  InputDecoration _buildInputDecoration(ThemeData theme, String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: theme.colorScheme.primary),
      filled: true,
      fillColor: theme.colorScheme.secondary.withOpacity(0.1),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5)),
    );
  }

  Future<void> _showSignOutConfirmationDialog(ThemeData theme) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Confirm Sign Out', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
          content: const Text('Are you sure you want to securely sign out of your account?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red.shade700,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                Navigator.of(context).pop();
                context.read<AuthBloc>().add(SignOutEvent());
                await LocalAuthService.logout();
                if (!mounted) return;
                Navigator.of(this.context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const UserSelectionScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.colorScheme.primary,
        centerTitle: false,
        actions: [
          if (!_isLoading && _errorMessage == null)
            IconButton(
              icon: const Icon(Icons.edit_note_rounded),
              tooltip: 'Edit Profile',
              onPressed: _showEditProfileSheet,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary)));
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchProfileData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final hasAvatar = _avatarPath.isNotEmpty;

    return RefreshIndicator(
      color: theme.colorScheme.primary,
      onRefresh: _fetchProfileData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2), width: 4),
                            boxShadow: [
                              BoxShadow(color: theme.colorScheme.primary.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 5)),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: theme.colorScheme.secondary.withOpacity(0.2),
                            backgroundImage: hasAvatar ? AssetImage(_avatarPath) : null,
                            child: !hasAvatar ? Icon(Icons.person, size: 60, color: theme.colorScheme.primary) : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _fullName,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _phoneNumber,
                            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildSectionHeader(theme, 'Personal Information'),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    theme: theme,
                    children: [
                      _buildInfoTile(theme, 'Date of Birth', _dateOfBirth, Icons.cake_outlined),
                      const Divider(height: 1, indent: 60),
                      _buildInfoTile(theme, 'Weight', _weightKg == 'Not recorded' || _weightKg.isEmpty ? 'Not recorded' : '$_weightKg kg', Icons.monitor_weight_outlined),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionHeader(theme, 'Medical Care'),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Doctor selection not available in this version.')),
                          );
                        },
                        child: Text(
                          'Change Provider',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: theme.colorScheme.secondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _buildInfoCard(
                    theme: theme,
                    children: [
                      _buildInfoTile(theme, 'Primary Care Physician', _doctorName, Icons.medical_services_outlined),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (LocalAuthService.isAshaWorker) ...[
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AshaCohortScreen(popOnSelect: true),
                          ),
                        ).then((_) => _fetchProfileData());
                      },
                      icon: const Icon(Icons.supervisor_account_rounded),
                      label: const Text('Switch Mother in ASHA Cohort'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => _showSignOutConfirmationDialog(theme),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
    );
  }

  Widget _buildInfoCard({required ThemeData theme, required List<Widget> children}) {
    return ChiguruClayCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Column(children: children),
    );
  }

  Widget _buildInfoTile(ThemeData theme, String title, String subtitle, IconData icon) {
    final dark = ChiguruClay.isDark(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: ChiguruClay.insetWellDecoration(
          context,
          radius: 14,
          tint: ChiguruTheme.emeraldPrimary,
        ),
        child: Icon(icon, color: ChiguruTheme.emeraldPrimary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: dark
              ? Colors.white.withValues(alpha: 0.7)
              : ChiguruTheme.inkSecondary,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : ChiguruTheme.inkPrimary,
        ),
      ),
    );
  }
}
