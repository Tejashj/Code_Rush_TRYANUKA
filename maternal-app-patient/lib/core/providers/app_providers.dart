import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:chiguru_app_interface/features/authentication/domain/usecases/patient_auth_usecases.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepositoryImpl(SupabaseService.clientOrNull);

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(
            sendPhoneOtpUseCase: SendPhoneOtpUseCase(authRepository),
            verifyOtpUseCase: VerifyOtpUseCase(authRepository),
            savePatientProfileUseCase:
                SavePatientProfileUseCase(authRepository),
            getCurrentProfileUseCase: GetCurrentProfileUseCase(authRepository),
            signOutUseCase: SignOutUseCase(authRepository),
          ),
        ),
      ],
      child: child,
    );
  }
}
