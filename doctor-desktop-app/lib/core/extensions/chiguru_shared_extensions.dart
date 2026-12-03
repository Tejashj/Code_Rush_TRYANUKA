import 'package:chiguru_shared/chiguru_shared.dart';

extension NstClassificationX on NstClassification {
  String get displayLabel => switch (this) {
        NstClassification.reactive => 'Reactive',
        NstClassification.nonReactive => 'Non-Reactive',
        NstClassification.sinusoidal => 'Sinusoidal',
        NstClassification.decelerationAlert => 'Deceleration Alert',
      };
}

extension LaborStageInferenceX on LaborStageInference {
  String get displayLabel => switch (this) {
        LaborStageInference.quiescent => 'Quiescent',
        LaborStageInference.braxtonHicks => 'Braxton-Hicks',
        LaborStageInference.prodromal => 'Prodromal',
        LaborStageInference.activeLabor => 'Active Labor',
      };
}

extension FetalKickContractionLogX on FetalKickContractionLog {
  double get kicksPerHour => durationMinutes > 0
      ? (fetalKickCount * 60.0) / durationMinutes
      : fetalKickCount.toDouble();
}
