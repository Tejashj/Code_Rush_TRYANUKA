import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SendOtpEvent extends AuthEvent {
  final String phone;

  const SendOtpEvent({required this.phone});

  @override
  List<Object?> get props => [phone];
}

class VerifyOtpEvent extends AuthEvent {
  final String verificationId;
  final String code;
  final String? phoneNumber;
  final bool isNewPatient;
  final String? fullName;
  final String? avatarPath;
  final ChiguruUserRole role;
  final String? district;

  const VerifyOtpEvent({
    required this.verificationId,
    required this.code,
    this.phoneNumber,
    this.isNewPatient = false,
    this.fullName,
    this.avatarPath,
    this.role = ChiguruUserRole.patient,
    this.district,
  });

  @override
  List<Object?> get props => [
        verificationId,
        code,
        phoneNumber,
        isNewPatient,
        fullName,
        avatarPath,
        role,
        district,
      ];
}

class CheckProfileEvent extends AuthEvent {}

class SignOutEvent extends AuthEvent {}
