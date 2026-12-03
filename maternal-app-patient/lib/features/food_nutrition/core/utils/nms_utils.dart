import 'dart:math';
import 'package:flutter/material.dart';

class PredictionItem {
  final int classId;
  final String label;
  final double confidence;
  final Rect rect; // Normalized coordinates [0.0, 1.0]

  PredictionItem({
    required this.classId,
    required this.label,
    required this.confidence,
    required this.rect,
  });
}

class NmsUtils {
  /// Calculates Intersection over Union (IoU) between two bounding box rectangles.
  static double calculateIoU(Rect a, Rect b) {
    final double left = max(a.left, b.left);
    final double top = max(a.top, b.top);
    final double right = min(a.right, b.right);
    final double bottom = min(a.bottom, b.bottom);

    final double width = max(0.0, right - left);
    final double height = max(0.0, bottom - top);
    final double intersectionArea = width * height;

    final double unionArea = (a.width * a.height) + (b.width * b.height) - intersectionArea;

    return unionArea > 0.0 ? intersectionArea / unionArea : 0.0;
  }

  /// Greedy Non-Maximum Suppression to eliminate overlapping detection candidates.
  static List<PredictionItem> applyNMS(List<PredictionItem> boxes, double iouThreshold) {
    // Sort candidate predictions descending by confidence score
    final List<PredictionItem> active = List.from(boxes)..sort((a, b) => b.confidence.compareTo(a.confidence));
    final List<PredictionItem> selected = [];

    while (active.isNotEmpty) {
      final current = active.removeAt(0);
      selected.add(current);

      active.removeWhere((box) => calculateIoU(current.rect, box.rect) > iouThreshold);
    }

    return selected;
  }
}
