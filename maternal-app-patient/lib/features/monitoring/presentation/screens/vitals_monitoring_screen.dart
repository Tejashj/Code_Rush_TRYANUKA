import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/user_digital_twin_repository.dart';
import 'package:chiguru_app_interface/features/monitoring/models/esp32_sensor_reading.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/widgets/single_zone_fsr_visualizer.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_http_polling_service.dart';
import 'package:chiguru_app_interface/features/monitoring/services/kick_labor_telemetry_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

typedef Esp32SensorService = Esp32HttpPollingService;

class MultiSensorScreen extends StatefulWidget {
  const MultiSensorScreen({
    super.key,
    this.initialTab = 0,
    this.pollingService,
  });

  /// `0` = ESP32 Live (`http://192.168.4.1/data`), `1` = Camera Finger-PPG.
  final int initialTab;

  /// Optional injectable polling service for deterministic testing.
  final Esp32HttpPollingService? pollingService;

  @override
  State<MultiSensorScreen> createState() => _MultiSensorScreenState();
}

class _MultiSensorScreenState extends State<MultiSensorScreen>
    with SingleTickerProviderStateMixin {
  late final Esp32HttpPollingService _polling;
  late final bool _ownsPolling;
  late final AnimationController _pulseController;
  final KickLaborTelemetryService _telemetry = KickLaborTelemetryService();

  late int _selectedTab;
  int _lastProcessedPacketCount = 0;
  DateTime? _lastAlertSentAt;
  static const Duration _alertDebounce = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 1);
    _ownsPolling = widget.pollingService == null;
    _polling = widget.pollingService ?? Esp32HttpPollingService();
    _polling.addListener(_onPollingUpdate);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
    unawaited(_telemetry.init());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _polling.removeListener(_onPollingUpdate);
    _polling.stopPolling();
    if (_ownsPolling) {
      _polling.dispose();
    }
    super.dispose();
  }

  void _onPollingUpdate() {
    final reading = _polling.latestReading;
    if (reading != null && _polling.packetCount != _lastProcessedPacketCount) {
      _lastProcessedPacketCount = _polling.packetCount;
      unawaited(_processLiveReading(reading));
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _processLiveReading(Esp32SensorReading reading) async {
    await _telemetry.ingest(reading);
    final score = _telemetry.aiRiskScore;
    if (score != null && score >= 50.0) {
      final now = DateTime.now();
      final canSend = _lastAlertSentAt == null ||
          now.difference(_lastAlertSentAt!) >= _alertDebounce;
      if (canSend) {
        _lastAlertSentAt = now;
        unawaited(
          FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'esp32_sos_${now.millisecondsSinceEpoch}',
              patientId:
                  LocalAuthService.effectivePatientId ?? 'local_patient',
              deviceId: 'esp32_fsr_ecg',
              alertType: 'esp32_vitals_anomaly',
              riskScore: score,
              severity:
                  score >= 75 ? RiskSeverity.critical : RiskSeverity.high,
              priorityTier: score >= 75 ? 'P0' : 'P1',
              heartRate: reading.bpm.toDouble(),
              spo2: 98.0,
              notes: _telemetry.aiRiskLabel,
              recordedAt: now,
            ),
          ),
        );
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Maternal Sensor Monitor'),
        centerTitle: true,
        actions: [
          if (_selectedTab == 0)
            IconButton(
              tooltip: 'Reset Session Counters',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                setState(() => _telemetry.resetSession());
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: _buildEsp32LiveBody(),
      ),
    );
  }

  Widget _buildEsp32LiveBody() {
    final reading = _polling.latestReading;
    final state = _polling.connectionState;
    final isPolling = _polling.isPolling;
    final isStale = _polling.isStale;

    final leadOff = reading != null &&
        (reading.leadOff || reading.loPlus != 0 || reading.loMinus != 0);
    final hasValidBpm =
        reading != null && reading.bpmValid && !leadOff && reading.bpm > 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildConnectionCard(state, isPolling),
          if (isStale) ...[
            const SizedBox(height: 10),
            _buildStaleBanner(),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.monitor_heart_outlined, size: 16),
                label: const Text('Cuffless PTT BP'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CufflessPttScreen()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMaternalEcgCard(reading, leadOff, hasValidBpm),
          const SizedBox(height: 12),
          _buildCufflessPttBpCard(),
          const SizedBox(height: 12),
          _buildSingleZoneFsrCard(reading),
          const SizedBox(height: 12),
          _buildDualTrackTelemetryCard(),
          const SizedBox(height: 12),
          _buildTechnicalDebugPanel(reading),
        ],
      ),
    );
  }

  Widget _buildConnectionCard(Esp32ConnectionState state, bool isPolling) {
    final (label, color) = switch (state) {
      Esp32ConnectionState.connected => (
          'Connected (4 Hz HTTP)',
          AppColors.riskNormal
        ),
      Esp32ConnectionState.connecting => (
          'Connecting to 192.168.4.1...',
          AppColors.riskWatch
        ),
      Esp32ConnectionState.reconnecting => (
          'Reconnecting (${_polling.currentPollDelay.inMilliseconds} ms backoff)...',
          AppColors.riskHighP1
        ),
      Esp32ConnectionState.disconnected => (
          'Disconnected',
          AppColors.textSecondary
        ),
    };

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wifi_tethering_rounded, color: color, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ESP32 Wi-Fi AP: ${Esp32HttpPollingService.wifiSsid}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        state == Esp32ConnectionState.disconnected
                            ? 'Connect your phone to the FSR-Monitor Wi-Fi network to start monitoring.'
                            : 'Password: ${Esp32HttpPollingService.wifiPassword}  •  GET http://192.168.4.1/data',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Packets: ${_polling.packetCount}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isPolling ? AppColors.riskCriticalP0 : AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed:
                    isPolling ? _polling.stopPolling : _polling.startPolling,
                icon: Icon(
                    isPolling ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(
                  isPolling
                      ? 'Disconnect ESP32 Stream'
                      : 'Connect via Wi-Fi (250 ms)',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaleBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.riskWatch.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.riskWatch),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.riskWatch),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Stale Telemetry: No valid packet from ESP32 for > 2.0 s. Check FSR-Monitor Wi-Fi.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaternalEcgCard(
    Esp32SensorReading? reading,
    bool leadOff,
    bool hasValidBpm,
  ) {
    final bpmText =
        (hasValidBpm && reading != null) ? '${reading.bpm} BPM' : '--';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) {
                    final scale =
                        hasValidBpm ? 1.0 + 0.18 * _pulseController.value : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Icon(
                        Icons.favorite_rounded,
                        color: hasValidBpm
                            ? Colors.redAccent
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ECG-Derived Maternal Heart Rate (Prototype)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
                Text(
                  bpmText,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: hasValidBpm
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              leadOff && reading != null
                  ? 'Electrode Status: Lead-Off (LO+: ${reading.loPlus}, LO-: ${reading.loMinus})'
                  : (hasValidBpm
                      ? 'Electrode Status: Good Contact  •  AI: ${_telemetry.aiRiskLabel}'
                      : 'Electrode Status: Awaiting valid ECG signal'),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: leadOff
                    ? AppColors.riskCriticalP0
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 105,
              child: _telemetry.ecgSpots.length < 2
                  ? const Center(
                      child: Text(
                        'Waiting for live ECG samples from ESP32...',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        titlesData: const FlTitlesData(show: false),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _telemetry.ecgSpots,
                            isCurved: true,
                            color: Colors.redAccent,
                            barWidth: 2.2,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCufflessPttBpCard() {
    final sbp = _telemetry.cufflessSbpMmHg;
    final dbp = _telemetry.cufflessDbpMmHg;
    final hasValidBp = sbp != null && dbp != null;
    final bpText = hasValidBp
        ? '${sbp.toStringAsFixed(0)}/${dbp.toStringAsFixed(0)} mmHg'
        : '--';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.monitor_heart_outlined,
                  color: hasValidBp ? AppColors.accent : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Cuffless PTT Blood Pressure (ESP32 Prototype)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
                Text(
                  bpText,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color:
                        hasValidBp ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _telemetry.pttStatus,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (hasValidBp) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    UserDigitalTwinRepository.instance.notifyBackendRecordChanged(
                      attribution:
                          'Synced ESP32 PTT BP ($bpText) & Kick Rate (${_telemetry.impulseRatePerHour().toStringAsFixed(1)}/hr)',
                      kickRatePerHr: _telemetry.impulseRatePerHour(),
                      contractionIntensityPct: _telemetry.laborIntensityPct,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Synced ESP32 session to Digital Twin'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: const Text('Sync Session to Digital Twin'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSingleZoneFsrCard(Esp32SensorReading? reading) {
    final fsrPressed = reading?.fsrPressed ?? false;
    final fsrLevel = reading?.fsrLevel ?? 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.touch_app_rounded, color: AppColors.accent, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Single-Zone Abdominal FSR Sensor',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleZoneFsrVisualizer(
              fsrPressed: fsrPressed,
              fsrLevel: fsrLevel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDualTrackTelemetryCard() {
    final spots = _telemetry.laborIntensitySpots;
    final minX = spots.isNotEmpty ? spots.first.x : 0.0;
    final maxX = spots.isNotEmpty ? spots.last.x : 10.0;
    final visibleImpulses = _telemetry.impulseEvents
        .where((e) => e.sampleIndex >= minX && e.sampleIndex <= maxX)
        .toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.stacked_line_chart_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Candidate Kick Impulse & Labor Intensity (Dual-Track)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
                Text(
                  _telemetry.patternStatus.label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _MetricPill(
                  label: 'Candidate Kick Impulse Rate',
                  value:
                      '${_telemetry.impulseRatePerHour().toStringAsFixed(1)} events/hr',
                ),
                _MetricPill(
                  label: 'Live Intensity',
                  value: '${_telemetry.laborIntensityPct.toStringAsFixed(0)}%',
                ),
                _MetricPill(
                  label: 'Duration',
                  value:
                      '${_telemetry.contractionDurationSec.toStringAsFixed(0)} s',
                ),
                _MetricPill(
                  label: 'Frequency',
                  value:
                      '${_telemetry.contractionFrequencyPer10Min.toStringAsFixed(1)} /10m',
                ),
                _MetricPill(
                  label: 'Count-to-10',
                  value: '${_telemetry.sessionImpulseCount}/10',
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: spots.length < 2
                  ? const Center(
                      child: Text(
                        'Waiting for live FSR telemetry...',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 100,
                        titlesData: const FlTitlesData(show: false),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: 30,
                              color: AppColors.riskWatch.withValues(alpha: 0.7),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                            HorizontalLine(
                              y: 70,
                              color:
                                  AppColors.riskCriticalP0.withValues(alpha: 0.7),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                          ],
                          verticalLines: visibleImpulses
                              .map(
                                (e) => VerticalLine(
                                  x: e.sampleIndex.toDouble(),
                                  color: Colors.purpleAccent
                                      .withValues(alpha: 0.8),
                                  strokeWidth: 2,
                                ),
                              )
                              .toList(),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: AppColors.accent,
                            barWidth: 2.4,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.accent.withValues(alpha: 0.18),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Note: FSR events are Candidate Kick Impulse / Pressure Events, not confirmed fetal kicks.',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalDebugPanel(Esp32SensorReading? reading) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        title: const Text(
          'Technical Debug Panel (Raw ESP32 & TFLite)',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              reading == null
                  ? 'No raw packet received yet.\n'
                      'TFLite Probs: p_base=${_telemetry.pBaseline.toStringAsFixed(2)}, '
                      'p_kick=${_telemetry.pImpulseKick.toStringAsFixed(2)}, '
                      'p_contr=${_telemetry.pContraction.toStringAsFixed(2)}'
                  : 'uptime_ms=${reading.uptimeMs}, bpm=${reading.bpm} (valid=${reading.bpmValid}), '
                      'lead_off=${reading.leadOff} (LO+=${reading.loPlus}, LO-=${reading.loMinus})\n'
                      'ecg_raw=${reading.ecgRaw}, ecg_signal=${reading.ecgSignal}\n'
                      'fsr_raw=${reading.fsrRaw}, fsr_baseline=${reading.fsrBaseline}, '
                      'fsr_level=${reading.fsrLevel}, fsr_pressed=${reading.fsrPressed}\n'
                      'TFLite Probs: p_baseline=${_telemetry.pBaseline.toStringAsFixed(2)}, '
                      'p_impulse_kick=${_telemetry.pImpulseKick.toStringAsFixed(2)}, '
                      'p_contraction=${_telemetry.pContraction.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.5,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
