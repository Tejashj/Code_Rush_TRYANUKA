import 'package:equatable/equatable.dart';

enum NstClassification {
  reactive,
  nonReactive('non_reactive'),
  sinusoidal,
  decelerationAlert('deceleration_alert');

  final String dbValue;
  const NstClassification([String? customValue]) : dbValue = customValue ?? '';

  String get wireValue => dbValue.isEmpty ? name : dbValue;

  static NstClassification fromString(String? value) {
    final v = (value ?? '').toLowerCase();
    for (final item in NstClassification.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return NstClassification.reactive;
  }
}

/// Output of Acoustic Pocket-Doppler Non-Stress Test (NST) analysis.
class DopplerNstResult extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime recordedAt;
  final double baselineFhrBpm;
  final double shortTermVariabilityMs;
  final int accelerationsCount;
  final int decelerationsCount;
  final NstClassification nstClassification;
  final List<double> fhrTraceBpm;
  final bool isSimulatedSource;

  const DopplerNstResult({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.recordedAt,
    required this.baselineFhrBpm,
    required this.shortTermVariabilityMs,
    required this.accelerationsCount,
    required this.decelerationsCount,
    required this.nstClassification,
    required this.fhrTraceBpm,
    this.isSimulatedSource = false,
  });

  factory DopplerNstResult.fromJson(Map<String, dynamic> json) {
    final rawTrace = json['fhr_trace_bpm'] ?? json['fhrTraceBpm'];
    final trace = rawTrace is List
        ? rawTrace.map((e) => (e as num).toDouble()).toList()
        : const <double>[];

    return DopplerNstResult(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      recordedAt: DateTime.tryParse(
            (json['recorded_at'] ?? json['recordedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      baselineFhrBpm:
          ((json['baseline_fhr_bpm'] ?? json['baselineFhrBpm'] ?? 140) as num)
              .toDouble(),
      shortTermVariabilityMs: ((json['short_term_variability_ms'] ??
                  json['shortTermVariabilityMs'] ??
                  8.5) as num)
          .toDouble(),
      accelerationsCount: ((json['accelerations_count'] ??
                  json['accelerationsCount'] ??
                  0) as num)
          .toInt(),
      decelerationsCount: ((json['decelerations_count'] ??
                  json['decelerationsCount'] ??
                  0) as num)
          .toInt(),
      nstClassification: NstClassification.fromString(
        (json['nst_classification'] ?? json['nstClassification']) as String?,
      ),
      fhrTraceBpm: trace,
      isSimulatedSource: json['is_simulated_source'] == true ||
          json['isSimulatedSource'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'recorded_at': recordedAt.toIso8601String(),
        'baseline_fhr_bpm': baselineFhrBpm,
        'short_term_variability_ms': shortTermVariabilityMs,
        'accelerations_count': accelerationsCount,
        'decelerations_count': decelerationsCount,
        'nst_classification': nstClassification.wireValue,
        'fhr_trace_bpm': fhrTraceBpm,
        'is_simulated_source': isSimulatedSource,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        recordedAt,
        baselineFhrBpm,
        shortTermVariabilityMs,
        accelerationsCount,
        decelerationsCount,
        nstClassification,
        fhrTraceBpm,
        isSimulatedSource,
      ];
}
