import 'package:equatable/equatable.dart';
import '../enums/user_role.dart';

/// Unified profile model for Mothers (`patient`), ASHA workers (`asha_worker`),
/// and linked consulting physicians (`doctor`).
class MaternalProfile extends Equatable {
  final String id;
  final ChiguruUserRole role;
  final String fullName;
  final String? phoneNumber;
  final String? avatarPath;
  final String? dateOfBirth;
  final double? weightKg;
  final String? consultingDoctorId;
  final String? ashaWorkerId;
  final String? district;
  final int? gestationalWeek;
  final String? fcmToken;
  final DateTime? createdAt;

  const MaternalProfile({
    required this.id,
    required this.role,
    required this.fullName,
    this.phoneNumber,
    this.avatarPath,
    this.dateOfBirth,
    this.weightKg,
    this.consultingDoctorId,
    this.ashaWorkerId,
    this.district,
    this.gestationalWeek,
    this.fcmToken,
    this.createdAt,
  });

  factory MaternalProfile.fromJson(Map<String, dynamic> json) {
    return MaternalProfile(
      id: (json['id'] ?? '').toString(),
      role: ChiguruUserRole.fromDb(json['role'] as String?),
      fullName: (json['full_name'] ?? json['fullName'] ?? json['name'] ?? 'Unknown').toString(),
      phoneNumber: (json['phone_number'] ?? json['phoneNumber']) as String?,
      avatarPath: (json['avatar_path'] ?? json['avatarPath']) as String?,
      dateOfBirth: (json['date_of_birth'] ?? json['dateOfBirth'])?.toString(),
      weightKg: json['weight_kg'] != null ? double.tryParse(json['weight_kg'].toString()) : null,
      consultingDoctorId: json['consulting_doctor_id'] as String?,
      ashaWorkerId: json['asha_worker_id'] as String?,
      district: json['district'] as String?,
      gestationalWeek: json['gestational_week'] != null
          ? int.tryParse(json['gestational_week'].toString())
          : null,
      fcmToken: json['fcm_token'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.dbValue,
        'full_name': fullName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (avatarPath != null) 'avatar_path': avatarPath,
        if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
        if (weightKg != null) 'weight_kg': weightKg,
        if (consultingDoctorId != null) 'consulting_doctor_id': consultingDoctorId,
        if (ashaWorkerId != null) 'asha_worker_id': ashaWorkerId,
        if (district != null) 'district': district,
        if (gestationalWeek != null) 'gestational_week': gestationalWeek,
        if (fcmToken != null) 'fcm_token': fcmToken,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };

  MaternalProfile copyWith({
    String? id,
    ChiguruUserRole? role,
    String? fullName,
    String? phoneNumber,
    String? avatarPath,
    String? dateOfBirth,
    double? weightKg,
    String? consultingDoctorId,
    String? ashaWorkerId,
    String? district,
    int? gestationalWeek,
    String? fcmToken,
    DateTime? createdAt,
  }) {
    return MaternalProfile(
      id: id ?? this.id,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarPath: avatarPath ?? this.avatarPath,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      weightKg: weightKg ?? this.weightKg,
      consultingDoctorId: consultingDoctorId ?? this.consultingDoctorId,
      ashaWorkerId: ashaWorkerId ?? this.ashaWorkerId,
      district: district ?? this.district,
      gestationalWeek: gestationalWeek ?? this.gestationalWeek,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        role,
        fullName,
        phoneNumber,
        avatarPath,
        dateOfBirth,
        weightKg,
        consultingDoctorId,
        ashaWorkerId,
        district,
        gestationalWeek,
        fcmToken,
        createdAt,
      ];
}

/// Assignment mapping an ASHA / Middle Health Worker to a Mother in their cohort.
class AshaAssignment extends Equatable {
  final String id;
  final String ashaWorkerId;
  final String patientId;
  final String? district;
  final String status;
  final DateTime assignedAt;

  const AshaAssignment({
    required this.id,
    required this.ashaWorkerId,
    required this.patientId,
    this.district,
    this.status = 'active',
    required this.assignedAt,
  });

  factory AshaAssignment.fromJson(Map<String, dynamic> json) => AshaAssignment(
        id: (json['id'] ?? '').toString(),
        ashaWorkerId: (json['asha_worker_id'] ?? '').toString(),
        patientId: (json['patient_id'] ?? '').toString(),
        district: json['district'] as String?,
        status: (json['status'] ?? 'active').toString(),
        assignedAt: DateTime.tryParse((json['assigned_at'] ?? '').toString()) ??
            DateTime.now().toUtc(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'asha_worker_id': ashaWorkerId,
        'patient_id': patientId,
        if (district != null) 'district': district,
        'status': status,
        'assigned_at': assignedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, ashaWorkerId, patientId, district, status, assignedAt];
}
