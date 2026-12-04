import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_event.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_state.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/patient_doctor_selection_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/patient_returning_login_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/widgets/auth_widgets.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PatientLoginScreen extends StatefulWidget {
  final ChiguruUserRole role;

  const PatientLoginScreen({
    super.key,
    this.role = ChiguruUserRole.patient,
  });

  @override
  State<PatientLoginScreen> createState() => _PatientLoginScreenState();
}

class _PatientLoginScreenState extends State<PatientLoginScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController(text: '+911234567893');
  final _districtController = TextEditingController(text: 'chiguru');
  final _smsCodeController = TextEditingController(text: '111111');
  final _formKey = GlobalKey<FormState>();

  bool _isPhoneValid = true;
  int _selectedAvatarIndex = 0;
  final List<String> _avatars = [
    'assets/images/avatar1.png',
    'assets/images/avatar2.png',
    'assets/images/avatar3.png',
    'assets/images/avatar4.png',
    'assets/images/avatar5.png',
  ];

  bool get _isAsha => widget.role == ChiguruUserRole.ashaWorker;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _districtController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? kAuthRed : kAuthBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  bool _validatePhone(String phone) =>
      RegExp(r'^\+91[1-9]\d{9}$').hasMatch(phone);

  void _sendOtp() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          SendOtpEvent(phone: _phoneController.text.trim()),
        );
  }

  void _verifyOtp(String verificationId) {
    if (_smsCodeController.text.length != 6) {
      _showMessage('Please enter a valid 6-digit OTP', isError: true);
      return;
    }
    context.read<AuthBloc>().add(
          VerifyOtpEvent(
            verificationId: verificationId,
            code: _smsCodeController.text.trim(),
            phoneNumber: _phoneController.text.trim(),
            isNewPatient: true,
            fullName: _nameController.text.trim(),
            avatarPath: _avatars[_selectedAvatarIndex],
            role: widget.role,
            district: _districtController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          _showMessage(state.message, isError: true);
        } else if (state is OtpSent) {
          _showMessage('OTP sent to ${_phoneController.text.trim()}!');
        } else if (state is Authenticated) {
          _showMessage('Sign in successful!');
          final nextScreen = state.profile.role == ChiguruUserRole.ashaWorker
              ? const AshaCohortScreen()
              : const PatientDoctorSelectionScreen();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => nextScreen),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        final isOtpStep = state is OtpSent;
        final isLoading = state is AuthLoading;

        return Stack(
          children: [
            AuthScaffold(
              title: isOtpStep
                  ? 'Verify OTP'
                  : (_isAsha ? 'ASHA Worker Sign Up' : 'Mother Sign Up'),
              body: Form(
                key: _formKey,
                child: isOtpStep
                    ? _buildOtpStep(state.verificationId)
                    : _buildSignUpStep(),
              ),
            ),
            if (isLoading) const AuthLoadingOverlay(),
          ],
        );
      },
    );
  }

  Widget _buildSignUpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AvatarSelector(
          avatarPaths: _avatars,
          selectedIndex: _selectedAvatarIndex,
          onSelect: (i) => setState(() => _selectedAvatarIndex = i),
        ),
        const SizedBox(height: 24),
        AuthTextField(
          label: 'Full Name',
          controller: _nameController,
          prefixIcon: Icons.person_outline_rounded,
          hintText: _isAsha ? 'ASHA worker full name' : 'Your full name',
          textCapitalization: TextCapitalization.words,
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Name cannot be empty' : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'Phone Number',
          controller: _phoneController,
          prefixIcon: Icons.phone_outlined,
          hintText: '+91XXXXXXXXXX',
          helperText: 'Format: +91 followed by 10 digits',
          keyboardType: TextInputType.phone,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Enter your phone number';
            if (!_validatePhone(v.trim())) {
              return 'Format: +91 followed by 10 digits';
            }
            return null;
          },
          onChanged: (v) =>
              setState(() => _isPhoneValid = _validatePhone(v.trim())),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'District / Block',
          controller: _districtController,
          prefixIcon: Icons.location_city_outlined,
          hintText: 'e.g. chiguru, chikkamagaluru',
        ),
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: 'Send OTP',
          onPressed: _isPhoneValid && _nameController.text.trim().isNotEmpty
              ? _sendOtp
              : null,
        ),
        const SizedBox(height: 24),
        const AuthDivider(),
        const SizedBox(height: 24),
        Center(
          child: AuthBottomLink(
            normalText: 'Already registered? ',
            linkText: 'Sign In.',
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PatientReturningLoginScreen(role: widget.role),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildOtpStep(String verificationId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Enter the 6-digit code sent to your phone.',
          style: TextStyle(fontSize: 14, color: kAuthGray, height: 1.5),
        ),
        const SizedBox(height: 24),
        AuthTextField(
          label: 'OTP Code',
          controller: _smsCodeController,
          prefixIcon: Icons.lock_outline_rounded,
          isPassword: true,
          hintText: '• • • • • •',
          keyboardType: TextInputType.number,
          maxLength: 6,
        ),
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: 'Verify & Sign In',
          onPressed: () => _verifyOtp(verificationId),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
