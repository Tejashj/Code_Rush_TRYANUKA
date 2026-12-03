import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Single-zone abdominal/uterine-inspired FSR pressure visualization.
///
/// Hardware limitation: uses ONE fixed FSR sensor at [sensorAlignment].
/// Does NOT render a multi-region spatial heatmap, does NOT animate a moving
/// spot, and does NOT label pressure as a confirmed fetal kick.
class PressureIndicator extends StatelessWidget {
  const PressureIndicator({
    super.key,
    required this.data,
    required this.isConnected,
    required this.isStale,
    this.sensorAlignment = const Alignment(0.0, 0.22),
  });

  final SensorDataModel? data;
  final bool isConnected;
  final bool isStale;

  /// Configurable fixed position of the single physical FSR sensor.
  final Alignment sensorAlignment;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final hasFreshData = isConnected && !isStale && d != null;
    final bool pressed = hasFreshData && d.fsrPressed;
    final int level = hasFreshData ? d.fsrLevel : 0;

    final String statusLabel;
    if (!hasFreshData) {
      statusLabel = 'No live sensor signal';
    } else if (pressed) {
      statusLabel = 'Pressure detected at sensor location';
    } else {
      statusLabel = 'No pressure detected';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Abdominal FSR Pressure Zone',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkSlate,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (pressed
                          ? ChiguruTheme.riskCriticalP0
                          : ChiguruTheme.riskNormal)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  hasFreshData ? '$level%' : '--%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: pressed
                        ? ChiguruTheme.riskCriticalP0
                        : ChiguruTheme.riskNormal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              height: 210,
              width: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: pressed
                      ? [
                          const Color(0xFFDCFCE7),
                          const Color(0xFFBBF7D0),
                        ]
                      : [
                          const Color(0xFFDCFCE7),
                          const Color(0xFF86EFAC),
                        ],
                ),
                border: Border.all(
                  color: pressed
                      ? ChiguruTheme.riskCriticalP0
                      : ChiguruTheme.riskNormal,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (pressed
                            ? ChiguruTheme.riskCriticalP0
                            : ChiguruTheme.riskNormal)
                        .withValues(alpha: 0.18),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Subtle uterine contour ring
                  Center(
                    child: Container(
                      width: 152,
                      height: 168,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(80),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.18),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  // Fixed, non-moving single FSR sensor hotspot
                  Align(
                    alignment: sensorAlignment,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      width: pressed ? 78 : 42,
                      height: pressed ? 78 : 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: pressed
                              ? [
                                  ChiguruTheme.riskCriticalP0
                                      .withValues(alpha: 0.88),
                                  ChiguruTheme.riskCriticalP0
                                      .withValues(alpha: 0.28),
                                  Colors.transparent,
                                ]
                              : [
                                  AppColors.primary.withValues(alpha: 0.35),
                                  Colors.transparent,
                                ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: pressed
                                ? ChiguruTheme.riskCriticalP0
                                : AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: pressed
                    ? ChiguruTheme.riskCriticalP0
                    : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Single-zone FSR sensor: external pressure or maternal movement can also affect this reading.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
