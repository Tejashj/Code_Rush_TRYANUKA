import 'package:equatable/equatable.dart';
import 'ambulance_dispatch_plan.dart';

/// Live bed, NICU warmer, O-Negative blood stock, and MgSO4 readiness snapshot
/// for a Chiguru PHC, CHC-FRU, or District Tertiary Hospital.
class FacilityReadinessSnapshot extends Equatable {
  final String facilityId;
  final String facilityName;
  final String taluk;
  final FacilityTier facilityTier;
  final int availableDeliveryBeds;
  final int availableNicuWarmers;
  final int oNegativeUnits;
  final int mgso4VialsReady;
  final bool bloodBankActive;
  final DateTime updatedAt;

  const FacilityReadinessSnapshot({
    required this.facilityId,
    required this.facilityName,
    required this.taluk,
    this.facilityTier = FacilityTier.phc,
    required this.availableDeliveryBeds,
    required this.availableNicuWarmers,
    required this.oNegativeUnits,
    required this.mgso4VialsReady,
    required this.bloodBankActive,
    required this.updatedAt,
  });

  factory FacilityReadinessSnapshot.fromJson(Map<String, dynamic> json) {
    return FacilityReadinessSnapshot(
      facilityId: (json['facility_id'] ?? json['facilityId'] ?? '').toString(),
      facilityName:
          (json['facility_name'] ?? json['facilityName'] ?? '').toString(),
      taluk: (json['taluk'] ?? '').toString(),
      facilityTier: FacilityTier.fromString(
        (json['facility_tier'] ?? json['facilityTier']) as String?,
      ),
      availableDeliveryBeds: ((json['available_delivery_beds'] ??
                  json['availableDeliveryBeds'] ??
                  0) as num)
              .toInt(),
      availableNicuWarmers: ((json['available_nicu_warmers'] ??
                  json['availableNicuWarmers'] ??
                  0) as num)
              .toInt(),
      oNegativeUnits:
          ((json['o_negative_units'] ?? json['oNegativeUnits'] ?? 0) as num)
              .toInt(),
      mgso4VialsReady:
          ((json['mgso4_vials_ready'] ?? json['mgso4VialsReady'] ?? 0) as num)
              .toInt(),
      bloodBankActive: json['blood_bank_active'] == true ||
          json['bloodBankActive'] == true,
      updatedAt: DateTime.tryParse(
            (json['updated_at'] ?? json['updatedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'facility_id': facilityId,
        'facility_name': facilityName,
        'taluk': taluk,
        'facility_tier': facilityTier.wireValue,
        'available_delivery_beds': availableDeliveryBeds,
        'available_nicu_warmers': availableNicuWarmers,
        'o_negative_units': oNegativeUnits,
        'mgso4_vials_ready': mgso4VialsReady,
        'blood_bank_active': bloodBankActive,
        'updated_at': updatedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        facilityId,
        facilityName,
        taluk,
        facilityTier,
        availableDeliveryBeds,
        availableNicuWarmers,
        oNegativeUnits,
        mgso4VialsReady,
        bloodBankActive,
        updatedAt,
      ];
}
