import 'package:chiguru_app_interface/features/asha/presentation/screens/asha_cohort_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_event.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_state.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/patient_login_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/widgets/auth_widgets.dart';
import 'package:chiguru_app_interface/features/shell/presentation/screens/patient_shell_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PatientReturningLoginScreen extends StatefulWidget {
  final ChiguruUserRole role;

  const PatientReturningLoginScreen({
    super.key,
    this.role = ChiguruUserRole.patient,
  });

  @override
  State<PatientReturningLoginScreen> createState() =>
      _PatientReturningLoginScreenState();
}

class _PatientReturningLoginScreenState
    extends State<PatientReturningLoginScreen> {
  final _phoneController = TextEditingController(text: '+911234567893');
  final _smsCodeController = TextEditingController(text: '111111');
  final _formKey = GlobalKey<FormState>();

  bool _isPhoneValid = true;

  @override
  void dispose() {
    _phoneController.dispose();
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
    context
        .read<AuthBloc>()
        .add(SendOtpEvent(phone: _phoneController.text.trim()));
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
            isNewPatient: false,
            role: widget.role,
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
          _showMessage('Welcome back!');
          final nextScreen = state.profile.role == ChiguruUserRole.ashaWorker
              ? const AshaCohortScreen()
              : const PatientShellScreen();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => nextScreen),
            (route) => false,
          );
        } else if (state is ProfileNotFound) {
          _showMessage(
            'No account found. Please sign up.',
            isError: true,
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => PatientLoginScreen(role: widget.role),
            ),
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
                  : (widget.role == ChiguruUserRole.ashaWorker
                      ? 'ASHA Worker Sign In'
                      : 'Mother Sign In'),
              body: Form(
                key: _formKey,
                child: isOtpStep
                    ? _buildOtpStep(state.verificationId)
                    : _buildSignInStep(),
              ),
            ),
            if (isLoading) const AuthLoadingOverlay(),
          ],
        );
      },
    );
  }

  Widget _buildSignInStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: 'Sign In',
          onPressed: _isPhoneValid ? _sendOtp : null,
        ),
        const SizedBox(height: 24),
        const AuthDivider(),
        const SizedBox(height: 24),
        Center(
          child: AuthBottomLink(
            normalText: "Don't have an account? ",
            linkText: 'Sign Up.',
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PatientLoginScreen(role: widget.role),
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
