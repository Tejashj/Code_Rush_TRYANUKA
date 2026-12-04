import 'package:equatable/equatable.dart';

enum FacilityTier {
  phc('phc', 'PHC'),
  chcFirstReferral('chc_first_referral', 'CHC First Referral Unit'),
  districtTertiaryNicu(
    'district_tertiary_nicu',
    'District Tertiary & NICU',
  );

  final String wireValue;
  final String displayLabel;
  const FacilityTier(this.wireValue, this.displayLabel);

  static FacilityTier fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in FacilityTier.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return FacilityTier.phc;
  }
}

enum MonsoonHazardLevel {
  clear('clear', 'Clear Route'),
  heavyRainSlip('heavy_rain_slip', 'Heavy Rain / Ghat Slip'),
  landslideDetour('landslide_detour', 'Landslide Detour'),
  bridgeSubmerged('bridge_submerged', 'Bridge Submerged Detour');

  final String wireValue;
  final String displayLabel;
  const MonsoonHazardLevel(this.wireValue, this.displayLabel);

  int get etaPenaltyMinutes => switch (this) {
        MonsoonHazardLevel.clear => 0,
        MonsoonHazardLevel.heavyRainSlip => 15,
        MonsoonHazardLevel.landslideDetour => 30,
        MonsoonHazardLevel.bridgeSubmerged => 45,
      };

  static MonsoonHazardLevel fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in MonsoonHazardLevel.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return MonsoonHazardLevel.clear;
  }
}

enum AmbulanceDispatchStatus {
  recommended('recommended', 'Recommended'),
  dispatched('dispatched', 'Dispatched'),
  enRoute('en_route', 'En Route'),
  arrived('arrived', 'Arrived');

  final String wireValue;
  final String displayLabel;
  const AmbulanceDispatchStatus(this.wireValue, this.displayLabel);

  static AmbulanceDispatchStatus fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in AmbulanceDispatchStatus.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return AmbulanceDispatchStatus.recommended;
  }
}

/// Chiguru monsoon- & terrain-aware 108/PHC ambulance referral dispatch plan.
class AmbulanceDispatchPlan extends Equatable {
  final String id;
  final String patientId;
  final String? alertId;
  final DateTime createdAt;
  final String originVillage;
  final String targetFacilityName;
  final FacilityTier facilityTier;
  final int estimatedEtaMinutes;
  final MonsoonHazardLevel monsoonHazardLevel;
  final String routeNotes;
  final String ambulanceAssigned;
  final AmbulanceDispatchStatus status;

  const AmbulanceDispatchPlan({
    this.id = '',
    required this.patientId,
    this.alertId,
    required this.createdAt,
    required this.originVillage,
    required this.targetFacilityName,
    required this.facilityTier,
    required this.estimatedEtaMinutes,
    required this.monsoonHazardLevel,
    required this.routeNotes,
    required this.ambulanceAssigned,
    required this.status,
  });

  AmbulanceDispatchPlan copyWith({
    AmbulanceDispatchStatus? status,
    String? ambulanceAssigned,
  }) {
    return AmbulanceDispatchPlan(
      id: id,
      patientId: patientId,
      alertId: alertId,
      createdAt: createdAt,
      originVillage: originVillage,
      targetFacilityName: targetFacilityName,
      facilityTier: facilityTier,
      estimatedEtaMinutes: estimatedEtaMinutes,
      monsoonHazardLevel: monsoonHazardLevel,
      routeNotes: routeNotes,
      ambulanceAssigned: ambulanceAssigned ?? this.ambulanceAssigned,
      status: status ?? this.status,
    );
  }

  factory AmbulanceDispatchPlan.fromJson(Map<String, dynamic> json) {
    return AmbulanceDispatchPlan(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      alertId: (json['alert_id'] ?? json['alertId']) as String?,
      createdAt: DateTime.tryParse(
            (json['created_at'] ?? json['createdAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      originVillage:
          (json['origin_village'] ?? json['originVillage'] ?? 'Chiguru Hamlet')
              .toString(),
      targetFacilityName: (json['target_facility_name'] ??
              json['targetFacilityName'] ??
              'Thirthahalli PHC')
          .toString(),
      facilityTier: FacilityTier.fromString(
        (json['facility_tier'] ?? json['facilityTier']) as String?,
      ),
      estimatedEtaMinutes: ((json['estimated_eta_minutes'] ??
                  json['estimatedEtaMinutes'] ??
                  30) as num)
              .toInt(),
      monsoonHazardLevel: MonsoonHazardLevel.fromString(
        (json['monsoon_hazard_level'] ?? json['monsoonHazardLevel']) as String?,
      ),
      routeNotes:
          (json['route_notes'] ?? json['routeNotes'] ?? '').toString(),
      ambulanceAssigned: (json['ambulance_assigned'] ??
              json['ambulanceAssigned'] ??
              '108-Chiguru-Unit')
          .toString(),
      status: AmbulanceDispatchStatus.fromString(
        (json['status']) as String?,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (alertId != null) 'alert_id': alertId,
        'created_at': createdAt.toIso8601String(),
        'origin_village': originVillage,
        'target_facility_name': targetFacilityName,
        'facility_tier': facilityTier.wireValue,
        'estimated_eta_minutes': estimatedEtaMinutes,
        'monsoon_hazard_level': monsoonHazardLevel.wireValue,
        'route_notes': routeNotes,
        'ambulance_assigned': ambulanceAssigned,
        'status': status.wireValue,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        alertId,
        createdAt,
        originVillage,
        targetFacilityName,
        facilityTier,
        estimatedEtaMinutes,
        monsoonHazardLevel,
        routeNotes,
        ambulanceAssigned,
        status,
      ];
}
