import 'package:chiguru_app_interface/features/subjective_vitals/core/bridge/biometric_stream_manager.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VisionBPSnapshot {
  final DateTime timestamp;
  final double compositeScore;
  final int systolic;
  final int diastolic;
  final BPRiskCategory risk;
  final double blurSeverity;

  const VisionBPSnapshot({
    required this.timestamp,
    required this.compositeScore,
    required this.systolic,
    required this.diastolic,
    required this.risk,
    required this.blurSeverity,
  });
}

final visionHistoryProvider =
    FutureProvider.family<List<VisionBPSnapshot>, int>((ref, count) async {
  final records =
      await ref.watch(biometricStreamProvider).fetchRecentVisionRecords(count);

  return records.map((r) {
    const systolicRange = 190.0 - 110.0;
    final composite =
        ((r.estimatedSystolic - 110.0) / systolicRange).clamp(0.0, 1.0);

    return VisionBPSnapshot(
      timestamp: r.timestamp,
      compositeScore: composite,
      systolic: r.estimatedSystolic,
      diastolic: r.estimatedDiastolic,
      risk: r.estimatedRisk,
      blurSeverity: r.blurSeverity,
    );
  }).toList();
});

final recentVisionHistoryProvider =
    FutureProvider<List<VisionBPSnapshot>>((ref) async {
  return ref.watch(visionHistoryProvider(7).future);
});
