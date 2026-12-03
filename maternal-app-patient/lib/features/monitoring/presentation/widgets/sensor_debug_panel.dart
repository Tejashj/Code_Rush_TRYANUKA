import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:flutter/material.dart';

/// Collapsible technical sensor telemetry panel for raw AD8232 & FSR values.
class SensorDebugPanel extends StatelessWidget {
  const SensorDebugPanel({
    super.key,
    required this.data,
    required this.isConnected,
  });

  final SensorDataModel? data;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        title: const Text(
          'Sensor Technical Information',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.darkSlate,
          ),
        ),
        subtitle: Text(
          isConnected && d != null
              ? 'Uptime ${d.uptimeMs} ms · Raw ECG ${d.ecgRaw} · FSR ${d.fsrRaw}'
              : 'Waiting for ESP32 telemetry',
          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          _row('ECG Raw', d != null ? '${d.ecgRaw}' : '--'),
          _row('ECG Signal', d != null ? '${d.ecgSignal}' : '--'),
          _row(
            'Lead-Off Status',
            d != null
                ? (d.leadOff
                    ? 'Lead Off (LO+ ${d.loPlus}, LO- ${d.loMinus})'
                    : 'Connected (LO+ ${d.loPlus}, LO- ${d.loMinus})')
                : '--',
          ),
          _row('FSR Raw (Baseline)',
              d != null ? '${d.fsrRaw} (${d.fsrBaseline})' : '--'),
          _row('FSR Relative Level', d != null ? '${d.fsrLevel}%' : '--'),
          _row(
            'FSR Pressed State',
            d != null ? (d.fsrPressed ? 'Pressed' : 'Not Pressed') : '--',
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.darkSlate,
            ),
          ),
        ],
      ),
    );
  }
}
