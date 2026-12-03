import 'package:chiguru_app_interface/features/authentication/domain/usecases/patient_auth_usecases.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_event.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendPhoneOtpUseCase sendPhoneOtpUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final SavePatientProfileUseCase savePatientProfileUseCase;
  final GetCurrentProfileUseCase getCurrentProfileUseCase;
  final SignOutUseCase signOutUseCase;

  AuthBloc({
    required this.sendPhoneOtpUseCase,
    required this.verifyOtpUseCase,
    required this.savePatientProfileUseCase,
    required this.getCurrentProfileUseCase,
    required this.signOutUseCase,
  }) : super(AuthInitial()) {
    on<SendOtpEvent>(_onSendOtpEvent);
    on<VerifyOtpEvent>(_onVerifyOtpEvent);
    on<CheckProfileEvent>(_onCheckProfileEvent);
    on<SignOutEvent>(_onSignOutEvent);
  }

  Future<void> _onSendOtpEvent(
      SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await sendPhoneOtpUseCase(phone: event.phone);
      emit(OtpSent(phone: event.phone, verificationId: event.phone));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onVerifyOtpEvent(
      VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await verifyOtpUseCase(
        verificationId: event.verificationId,
        code: event.code,
        role: event.role,
      );

      if (event.isNewPatient) {
        if (event.fullName == null || event.avatarPath == null) {
          emit(const AuthError(
              message: 'Full name and avatar are required for registration.'));
          return;
        }
        await savePatientProfileUseCase(
          fullName: event.fullName!,
          phoneNumber: event.phoneNumber ?? event.verificationId,
          avatarPath: event.avatarPath!,
          role: event.role,
          district: event.district,
        );
      }

      add(CheckProfileEvent());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onCheckProfileEvent(
      CheckProfileEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final profile = await getCurrentProfileUseCase();
      if (profile != null) {
        emit(Authenticated(profile: profile));
      } else {
        emit(ProfileNotFound());
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignOutEvent(
      SignOutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await signOutUseCase();
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}
