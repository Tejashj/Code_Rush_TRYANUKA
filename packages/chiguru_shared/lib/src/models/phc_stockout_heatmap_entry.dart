import 'package:equatable/equatable.dart';

/// Regional Chiguru PHC/FRU drug stockout and high-risk patient stress entry.
class PhcStockoutHeatmapEntry extends Equatable {
  final String facilityId;
  final String facilityName;
  final String taluk;
  final double latitude;
  final double longitude;
  final int activeHighRiskCount;
  final String ironFolateStockStatus; // adequate | low | stockout
  final String oxytocinStockStatus; // adequate | low | stockout
  final String mgso4StockStatus; // adequate | low | stockout
  final int bloodUnitsAvailable;
  final double compositeStressScore; // 0-100
  final DateTime updatedAt;

  const PhcStockoutHeatmapEntry({
    required this.facilityId,
    required this.facilityName,
    required this.taluk,
    required this.latitude,
    required this.longitude,
    required this.activeHighRiskCount,
    required this.ironFolateStockStatus,
    required this.oxytocinStockStatus,
    required this.mgso4StockStatus,
    required this.bloodUnitsAvailable,
    required this.compositeStressScore,
    required this.updatedAt,
  });

  factory PhcStockoutHeatmapEntry.fromJson(Map<String, dynamic> json) {
    return PhcStockoutHeatmapEntry(
      facilityId: (json['facility_id'] ?? json['facilityId'] ?? '').toString(),
      facilityName:
          (json['facility_name'] ?? json['facilityName'] ?? '').toString(),
      taluk: (json['taluk'] ?? '').toString(),
      latitude: ((json['latitude'] ?? 0.0) as num).toDouble(),
      longitude: ((json['longitude'] ?? 0.0) as num).toDouble(),
      activeHighRiskCount: ((json['active_high_risk_count'] ??
                  json['activeHighRiskCount'] ??
                  0) as num)
              .toInt(),
      ironFolateStockStatus: (json['iron_folate_stock_status'] ??
              json['ironFolateStockStatus'] ??
              'adequate')
          .toString(),
      oxytocinStockStatus: (json['oxytocin_stock_status'] ??
              json['oxytocinStockStatus'] ??
              'adequate')
          .toString(),
      mgso4StockStatus: (json['mgso4_stock_status'] ??
              json['mgso4StockStatus'] ??
              'adequate')
          .toString(),
      bloodUnitsAvailable: ((json['blood_units_available'] ??
                  json['bloodUnitsAvailable'] ??
                  0) as num)
              .toInt(),
      compositeStressScore: ((json['composite_stress_score'] ??
                  json['compositeStressScore'] ??
                  0.0) as num)
              .toDouble(),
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
        'latitude': latitude,
        'longitude': longitude,
        'active_high_risk_count': activeHighRiskCount,
        'iron_folate_stock_status': ironFolateStockStatus,
        'oxytocin_stock_status': oxytocinStockStatus,
        'mgso4_stock_status': mgso4StockStatus,
        'blood_units_available': bloodUnitsAvailable,
        'composite_stress_score': compositeStressScore,
        'updated_at': updatedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        facilityId,
        facilityName,
        taluk,
        latitude,
        longitude,
        activeHighRiskCount,
        ironFolateStockStatus,
        oxytocinStockStatus,
        mgso4StockStatus,
        bloodUnitsAvailable,
        compositeStressScore,
        updatedAt,
      ];
}
