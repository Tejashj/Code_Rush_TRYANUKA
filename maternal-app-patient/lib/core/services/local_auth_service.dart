import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the logged-in Mother or ASHA Worker session and tracks the active
/// mother cohort target when an ASHA worker acts on a mother's behalf.
abstract final class LocalAuthService {
  static SharedPreferences? _prefs;

  static const _userIdKey = 'current_user_id';
  static const _roleKey = 'current_user_role';
  static const _nameKey = 'current_user_name';
  static const _districtKey = 'current_user_district';
  static const _activePatientIdKey = 'active_patient_id';
  static const _activePatientNameKey = 'active_patient_name';
  static const _activePatientDistrictKey = 'active_patient_district';

  /// Reactive notifier emitted whenever the active mother context changes.
  static final ValueNotifier<String?> activePatientNotifier =
      ValueNotifier<String?>(null);

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    activePatientNotifier.value = effectivePatientId;
  }

  static String? get currentUserId => _prefs?.getString(_userIdKey);

  static ChiguruUserRole get currentRole =>
      ChiguruUserRole.fromDb(_prefs?.getString(_roleKey));

  static bool get isAshaWorker => currentRole == ChiguruUserRole.ashaWorker;

  static String get currentUserName =>
      _prefs?.getString(_nameKey) ?? (isAshaWorker ? 'ASHA Worker' : 'Mother');

  static String get currentDistrict =>
      _prefs?.getString(_districtKey) ?? 'chiguru';

  /// For mothers, returns their own [currentUserId].
  /// For ASHA workers, returns the selected mother's ID (or falls back to [currentUserId]).
  static String? get effectivePatientId {
    if (isAshaWorker) {
      return _prefs?.getString(_activePatientIdKey) ?? currentUserId;
    }
    return currentUserId;
  }

  static String get activePatientName {
    if (isAshaWorker) {
      return _prefs?.getString(_activePatientNameKey) ?? 'Select Mother';
    }
    return currentUserName;
  }

  static String get activePatientDistrict {
    if (isAshaWorker) {
      return _prefs?.getString(_activePatientDistrictKey) ?? currentDistrict;
    }
    return currentDistrict;
  }

  static bool get hasSelectedCohortPatient =>
      !isAshaWorker || _prefs?.getString(_activePatientIdKey) != null;

  static Future<void> login(
    String userId, {
    ChiguruUserRole role = ChiguruUserRole.patient,
    String? fullName,
    String? district,
  }) async {
    final safeRole =
        role == ChiguruUserRole.doctor ? ChiguruUserRole.patient : role;
    await _prefs?.setString(_userIdKey, userId);
    await _prefs?.setString(_roleKey, safeRole.dbValue);
    if (fullName != null) {
      await _prefs?.setString(_nameKey, fullName);
    }
    if (district != null && district.isNotEmpty) {
      await _prefs?.setString(_districtKey, district);
    }
    if (safeRole == ChiguruUserRole.patient) {
      await _prefs?.setString(_activePatientIdKey, userId);
      if (fullName != null) {
        await _prefs?.setString(_activePatientNameKey, fullName);
      }
      if (district != null) {
        await _prefs?.setString(_activePatientDistrictKey, district);
      }
    } else {
      await _prefs?.remove(_activePatientIdKey);
      await _prefs?.remove(_activePatientNameKey);
      await _prefs?.remove(_activePatientDistrictKey);
    }
    activePatientNotifier.value = effectivePatientId;
  }

  static Future<void> setActiveCohortPatient(MaternalProfile mother) async {
    await _prefs?.setString(_activePatientIdKey, mother.id);
    await _prefs?.setString(_activePatientNameKey, mother.fullName);
    if (mother.district != null && mother.district!.isNotEmpty) {
      await _prefs?.setString(_activePatientDistrictKey, mother.district!);
    }
    activePatientNotifier.value = mother.id;
  }

  static Future<void> logout() async {
    await _prefs?.remove(_userIdKey);
    await _prefs?.remove(_roleKey);
    await _prefs?.remove(_nameKey);
    await _prefs?.remove(_districtKey);
    await _prefs?.remove(_activePatientIdKey);
    await _prefs?.remove(_activePatientNameKey);
    await _prefs?.remove(_activePatientDistrictKey);
    activePatientNotifier.value = null;
  }
}
