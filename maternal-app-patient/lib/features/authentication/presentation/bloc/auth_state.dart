import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class OtpSent extends AuthState {
  final String phone;
  final String verificationId;

  const OtpSent({required this.phone, required this.verificationId});

  @override
  List<Object?> get props => [phone, verificationId];
}

class Authenticated extends AuthState {
  final MaternalProfile profile;

  const Authenticated({required this.profile});

  @override
  List<Object?> get props => [profile];
}

class Unauthenticated extends AuthState {}

class ProfileNotFound extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
