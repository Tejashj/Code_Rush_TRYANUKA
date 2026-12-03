import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_sensor_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Displays ESP32 Wi-Fi connection status independently of sensor validity,
/// including reconnecting state, >2s stale-data warning, and `FSR-Monitor`
/// Wi-Fi connection instructions.
class SensorConnectionStatus extends StatelessWidget {
  const SensorConnectionStatus({
    super.key,
    required this.connectionState,
    required this.isStale,
    required this.esp32Restarted,
    this.lastError,
    this.onRetry,
  });

  final Esp32ConnectionState connectionState;
  final bool isStale;
  final bool esp32Restarted;
  final String? lastError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final (Color dotColor, String title, String subtitle, IconData icon) =
        switch (connectionState) {
      Esp32ConnectionState.connected => (
          ChiguruTheme.riskNormal,
          'ESP32 Connected',
          'Streaming live telemetry from http://192.168.4.1/data',
          Icons.wifi_tethering_rounded,
        ),
      Esp32ConnectionState.connecting => (
          ChiguruTheme.riskWatch,
          'Connecting to ESP32...',
          'Polling http://192.168.4.1/data over local Wi-Fi',
          Icons.sync_rounded,
        ),
      Esp32ConnectionState.reconnecting => (
          ChiguruTheme.riskWatch,
          'Reconnecting to ESP32...',
          lastError ?? 'Communication interrupted — retrying with backoff',
          Icons.wifi_find_rounded,
        ),
      Esp32ConnectionState.disconnected => (
          ChiguruTheme.riskCriticalP0,
          'ESP32 Disconnected',
          'Connect your phone to the FSR-Monitor Wi-Fi network to start monitoring.',
          Icons.wifi_off_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dotColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, size: 18, color: dotColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkSlate,
                  ),
                ),
              ),
              if (connectionState == Esp32ConnectionState.connecting ||
                  connectionState == Esp32ConnectionState.reconnecting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (onRetry != null &&
                  connectionState == Esp32ConnectionState.disconnected)
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Retry'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          if (connectionState == Esp32ConnectionState.disconnected) ...[
            const SizedBox(height: 6),
            const Text(
              'Wi-Fi SSID: FSR-Monitor · Password: 12345678',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
          if (isStale) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: ChiguruTheme.riskWatch.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 16, color: ChiguruTheme.riskWatch),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Stale sensor data — no successful update in > 2s.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkSlate,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (esp32Restarted && !isStale) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'ESP32 module restarted — re-establishing baseline.',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkSlate,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
