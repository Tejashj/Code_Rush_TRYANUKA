import 'package:chiguru_shared/chiguru_shared.dart';

abstract class AuthRepository {
  Future<void> sendOtp({required String phone});
  Future<void> verifyOtp({
    required String verificationId,
    required String code,
    ChiguruUserRole role = ChiguruUserRole.patient,
  });
  Future<void> saveUserProfile({
    required String fullName,
    required String phoneNumber,
    required String avatarPath,
    ChiguruUserRole role = ChiguruUserRole.patient,
    String? district,
  });
  Future<MaternalProfile?> getCurrentProfile();
  Future<void> signOut();
}

class SendPhoneOtpUseCase {
  final AuthRepository repository;
  SendPhoneOtpUseCase(this.repository);

  Future<void> call({required String phone}) {
    return repository.sendOtp(phone: phone);
  }
}

class VerifyOtpUseCase {
  final AuthRepository repository;
  VerifyOtpUseCase(this.repository);

  Future<void> call({
    required String verificationId,
    required String code,
    ChiguruUserRole role = ChiguruUserRole.patient,
  }) {
    return repository.verifyOtp(
      verificationId: verificationId,
      code: code,
      role: role,
    );
  }
}

class SavePatientProfileUseCase {
  final AuthRepository repository;
  SavePatientProfileUseCase(this.repository);

  Future<void> call({
    required String fullName,
    required String phoneNumber,
    required String avatarPath,
    ChiguruUserRole role = ChiguruUserRole.patient,
    String? district,
  }) {
    return repository.saveUserProfile(
      fullName: fullName,
      phoneNumber: phoneNumber,
      avatarPath: avatarPath,
      role: role,
      district: district,
    );
  }
}

class GetCurrentProfileUseCase {
  final AuthRepository repository;
  GetCurrentProfileUseCase(this.repository);

  Future<MaternalProfile?> call() {
    return repository.getCurrentProfile();
  }
}

class SignOutUseCase {
  final AuthRepository repository;
  SignOutUseCase(this.repository);

  Future<void> call() {
    return repository.signOut();
  }
}
