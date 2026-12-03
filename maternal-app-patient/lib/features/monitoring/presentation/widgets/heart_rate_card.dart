import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Displays prototype AD8232 ECG-derived maternal heart rate.
/// Strictly shows `'--'` when disconnected, stale, [leadOff] is true,
/// or [bpmValid] is false. Never fabricates or displays stale BPM.
class HeartRateCard extends StatefulWidget {
  const HeartRateCard({
    super.key,
    required this.data,
    required this.isConnected,
    required this.isStale,
  });

  final SensorDataModel? data;
  final bool isConnected;
  final bool isStale;

  @override
  State<HeartRateCard> createState() => _HeartRateCardState();
}

class _HeartRateCardState extends State<HeartRateCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
      lowerBound: 0.92,
      upperBound: 1.10,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant HeartRateCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final active = widget.isConnected &&
        !widget.isStale &&
        (widget.data?.isBpmDisplayValid ?? false);
    if (active) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final hasFreshData = widget.isConnected && !widget.isStale && d != null;
    final String bpmText =
        hasFreshData && d.isBpmDisplayValid ? '${d.bpm}' : '--';

    final String electrodeStatus;
    final String ecgSignalStatus;
    final Color statusColor;

    if (!hasFreshData) {
      electrodeStatus = 'Waiting for ESP32 connection';
      ecgSignalStatus = widget.isStale ? 'Stale signal' : 'Unavailable';
      statusColor = AppColors.textSecondary;
    } else if (d.leadOff) {
      electrodeStatus = 'Electrodes not detected';
      ecgSignalStatus = 'Lead off (LO+ ${d.loPlus}, LO- ${d.loMinus})';
      statusColor = ChiguruTheme.riskCriticalP0;
    } else if (!d.bpmValid || d.bpm <= 0) {
      electrodeStatus = 'Electrodes attached';
      ecgSignalStatus = 'Waiting for ECG signal';
      statusColor = ChiguruTheme.riskWatch;
    } else {
      electrodeStatus = 'Electrodes attached';
      ecgSignalStatus = 'ECG signal valid';
      statusColor = ChiguruTheme.riskNormal;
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
              ScaleTransition(
                scale: _pulseController,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ChiguruTheme.riskCriticalP0.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: ChiguruTheme.riskCriticalP0,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ECG-Derived Heart Rate (Prototype)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkSlate,
                      ),
                    ),
                    Text(
                      'AD8232 maternal ECG estimate (not fetal HR)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    bpmText,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: bpmText == '--'
                          ? AppColors.textSecondary
                          : AppColors.darkSlate,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'BPM',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _statusChip(Icons.sensors_rounded, ecgSignalStatus, statusColor),
              _statusChip(
                Icons.cable_rounded,
                electrodeStatus,
                hasFreshData && d.leadOff
                    ? ChiguruTheme.riskCriticalP0
                    : AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
