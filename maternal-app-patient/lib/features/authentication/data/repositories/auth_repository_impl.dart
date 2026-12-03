import 'dart:async';

import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/authentication/domain/usecases/patient_auth_usecases.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient? supabaseClient;

  AuthRepositoryImpl(this.supabaseClient);

  @override
  Future<void> sendOtp({required String phone}) async {
    // Development OTP flow: instant transition to OTP verification step.
  }

  @override
  Future<void> verifyOtp({
    required String verificationId,
    required String code,
    ChiguruUserRole role = ChiguruUserRole.patient,
  }) async {
    final safeRole =
        role == ChiguruUserRole.doctor ? ChiguruUserRole.patient : role;
    final sanitizedPhone = verificationId.replaceAll(RegExp(r'[^0-9]'), '');

    if (supabaseClient == null) {
      // Offline fallback session
      await LocalAuthService.login(
        'local_${sanitizedPhone.isEmpty ? 'user' : sanitizedPhone}',
        role: safeRole,
      );
      return;
    }

    final dummyEmail = 'test_$sanitizedPhone@example.com';
    const password = 'password123';

    AuthResponse? authResp;
    try {
      authResp = await supabaseClient!.auth
          .signInWithPassword(email: dummyEmail, password: password);
    } catch (_) {
      authResp = await supabaseClient!.auth
          .signUp(email: dummyEmail, password: password);
    }

    final userId = authResp.user?.id ?? 'user_$sanitizedPhone';
    await LocalAuthService.login(userId, role: safeRole);
    unawaited(
      FirebaseSyncService.instance.registerDeviceToken(
        userId: userId,
        role: safeRole.dbValue,
        district: LocalAuthService.currentDistrict,
      ),
    );
  }

  @override
  Future<void> saveUserProfile({
    required String fullName,
    required String phoneNumber,
    required String avatarPath,
    ChiguruUserRole role = ChiguruUserRole.patient,
    String? district,
  }) async {
    final safeRole =
        role == ChiguruUserRole.doctor ? ChiguruUserRole.patient : role;
    final userId = LocalAuthService.currentUserId;
    if (userId == null) throw Exception('No user logged in.');

    await LocalAuthService.login(
      userId,
      role: safeRole,
      fullName: fullName,
      district: district,
    );

    if (supabaseClient == null) return;

    await supabaseClient!.from(ChiguruSchema.profilesTable).upsert({
      'id': userId,
      'role': safeRole.dbValue,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'avatar_path': avatarPath,
      if (district != null && district.isNotEmpty) 'district': district,
    });
  }

  @override
  Future<MaternalProfile?> getCurrentProfile() async {
    final userId = LocalAuthService.currentUserId;
    if (userId == null) return null;

    if (supabaseClient == null) {
      return MaternalProfile(
        id: userId,
        role: LocalAuthService.currentRole,
        fullName: LocalAuthService.currentUserName,
        district: LocalAuthService.currentDistrict,
      );
    }

    final response = await supabaseClient!
        .from(ChiguruSchema.profilesTable)
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    final profile = MaternalProfile.fromJson(response);
    await LocalAuthService.login(
      profile.id,
      role: profile.role,
      fullName: profile.fullName,
      district: profile.district,
    );
    return profile;
  }

  @override
  Future<void> signOut() async {
    await LocalAuthService.logout();
    if (supabaseClient != null) {
      await supabaseClient!.auth.signOut();
    }
  }
}
