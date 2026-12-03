import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/demo_cohort_bootstrapper.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/core/services/teammate1_esp32_bridge.dart';
import 'package:chiguru_app_interface/features/anemia_screener/services/anemia_screener_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/blood_loss_screener/services/blood_loss_screener_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_app_interface/features/doppler_nst/services/doppler_nst_analyzer_service.dart';
import 'package:chiguru_app_interface/features/pph_shock/services/pph_shock_analyzer_service.dart';
import 'package:chiguru_app_interface/features/voice_triage/services/vernacular_clinical_mapper.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

class JudgeDemoControlScreen extends StatefulWidget {
  const JudgeDemoControlScreen({super.key});

  @override
  State<JudgeDemoControlScreen> createState() => _JudgeDemoControlScreenState();
}

class _JudgeDemoControlScreenState extends State<JudgeDemoControlScreen> {
  String _lastLog = 'Ready. Tap any clinical scenario or toggle ESP32 emulator.';
  bool _runningScenario = false;

  Future<void> _flushQueue() async {
    final flushed = await Teammate1Esp32Bridge.instance.flushOfflineQueueNow();
    if (!mounted) return;
    setState(() {
      _lastLog = 'Flushed $flushed queued offline packets to Supabase / Firebase.';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Flushed $flushed queued offline packets'),
        backgroundColor: AppColors.tealAccent,
      ),
    );
  }

  Future<void> _triggerScenario(int idx) async {
    if (_runningScenario) return;
    setState(() => _runningScenario = true);
    final pid = LocalAuthService.effectivePatientId ?? 'demo_mother_malnad';
    final bridge = Teammate1Esp32Bridge.instance;

    try {
      switch (idx) {
        case 1:
          // 1. Stealth Preeclampsia Drift (+18 mmHg + Kannada voice triage)
          final voice = VernacularClinicalMapper.parse(
            transcript: 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ ಇದೆ',
            patientId: pid,
            recordedByUserId: LocalAuthService.currentUserId,
          );
          final dt = await DigitalTwinService.instance.evaluatePatient(
            patientId: pid,
            currentSystolic: 132.0,
            currentDiastolic: 86.0,
            hrAnomalyScore: 0.68,
            subjectiveScore: 0.78,
            syncToCloud: true,
          );
          await SupabaseClinicalSyncService.instance
              .syncVoiceTriageResult(voice);
          await FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'demo_pe_${DateTime.now().millisecondsSinceEpoch}',
              patientId: pid,
              recordedByUserId: LocalAuthService.currentUserId,
              deviceId: 'digital_twin_voice_fusion',
              alertType: 'STEALTH_PREECLAMPSIA_DRIFT',
              riskScore: dt.forecast.preeclampsiaRisk72h.clamp(78.0, 99.0),
              severity: RiskSeverity.critical,
              priorityTier: 'P0',
              systolicBp: 132.0,
              diastolicBp: 86.0,
              notes:
                  '+18 mmHg personal BP drift + Kannada voice triage (headache & blurred vision).',
              recordedAt: DateTime.now().toUtc(),
            ),
          );
          _lastLog =
              'Scenario 1 dispatched: Digital Twin 72h PE=${dt.forecast.preeclampsiaRisk72h}%, Voice lang=${voice.detectedLanguage}, P0 sent.';
        case 2:
          // 2. Severe Maternal Anemia (Hb 6.3 g/dL -> IV Iron Sucrose referral)
          final severeAnemia = AnemiaScreeningResult(
            id: 'demo_an_${DateTime.now().millisecondsSinceEpoch}',
            patientId: pid,
            recordedByUserId: LocalAuthService.currentUserId,
            scannedAt: DateTime.now().toUtc(),
            captureSite: AnemiaCaptureSite.conjunctiva,
            estimatedHbGdl: 6.3,
            anemiaTier: AnemiaTier.severe,
            confidenceScore: 0.92,
            whiteBalanceCalibrated: true,
            needsIronSucroseReferral: true,
          );
          await AnemiaScreenerService.instance.saveAndSync(severeAnemia);
          _lastLog =
              'Scenario 2 dispatched: Hb 6.3 g/dL (Severe) -> IV Iron Sucrose referral & P0 alert sent.';
        case 3:
          // 3. Occult PPH (Compensatory Reserve 26/100 + 620 mL cumulative pad loss)
          final (ecg, ppg, sbp) =
              PphShockAnalyzerService.generateSimulatedDualWaveforms(stage: 2);
          final pph = await PphShockAnalyzerService.instance.assessDualWaveforms(
            ecgSamples: ecg,
            ppgSamples: ppg,
            systolicBp: sbp,
            patientId: pid,
            autoEscalateUrgent: false,
          );
          final reserveAdjusted = PphShockAssessment(
            id: pph.id,
            patientId: pid,
            recordedByUserId: LocalAuthService.currentUserId,
            assessedAt: pph.assessedAt,
            heartRateBpm: pph.heartRateBpm,
            systolicBp: pph.systolicBp,
            shockIndex: pph.shockIndex,
            ppgPerfusionIndex: pph.ppgPerfusionIndex,
            dicroticNotchPresent: false,
            compensatoryReserveScore: 26.0,
            riskTier: PphRiskTier.preCrashWarning,
            estimatedMinutesToDecompensation: 18,
          );
          await PphShockAnalyzerService.instance.saveAndSync(reserveAdjusted);
          final padLog = BloodLossGravimetricLog(
            id: 'demo_bl_${DateTime.now().millisecondsSinceEpoch}',
            patientId: pid,
            recordedByUserId: LocalAuthService.currentUserId,
            capturedAt: DateTime.now().toUtc(),
            estimatedVolumeMl: 280.0,
            cumulative24hMl: 620.0,
            lochiaStage: LochiaStage.hemorrhagic,
            referenceCalibrated: true,
            pphAlertTriggered: true,
          );
          await BloodLossScreenerService.instance.saveAndSync(padLog);
          _lastLog =
              'Scenario 3 dispatched: Compensatory Reserve 26/100 + 620 mL cumulative blood loss -> P0 PPH alert sent.';
        default:
          // 4. Fetal Late Deceleration (102 bpm Doppler NST + Agumbe Ghat ambulance dispatch)
          final env = DopplerNstAnalyzerService.generateSimulatedEnvelope(
            scenario: 'deceleration',
          );
          final nst = await DopplerNstAnalyzerService.instance.analyzeEnvelope(
            env,
            patientId: pid,
            isSimulatedSource: true,
          );
          await DopplerNstAnalyzerService.instance.saveAndSync(nst);
          await FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'demo_nst_${DateTime.now().millisecondsSinceEpoch}',
              patientId: pid,
              recordedByUserId: LocalAuthService.currentUserId,
              district: 'shivamogga_agumbe',
              deviceId: 'doppler_nst_ambulance_bridge',
              alertType: 'FETAL_LATE_DECEL_AMBULANCE_DISPATCH',
              riskScore: 96.0,
              severity: RiskSeverity.critical,
              priorityTier: 'P0',
              notes:
                  'Fetal bradycardia/late decel (${nst.baselineFhrBpm} bpm) — Agumbe Ghat monsoon 108 ambulance dispatch requested.',
              recordedAt: DateTime.now().toUtc(),
            ),
          );
          _lastLog =
              'Scenario 4 dispatched: NST ${nst.baselineFhrBpm} bpm (${nst.nstClassification.wireValue}) + Agumbe Ghat ambulance P0 sent.';
      }
      bridge.enqueueOfflineTask(() async {});
    } finally {
      if (mounted) {
        setState(() => _runningScenario = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bridge = Teammate1Esp32Bridge.instance;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Live Hardware & Demo Control'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            const Text(
              'Live Telemetry & Cloud Connectivity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<bool>(
              valueListenable: bridge.connectedNotifier,
              builder: (_, espConnected, __) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusBadge(
                      label: 'Supabase Cloud',
                      active: SupabaseService.isConfigured,
                    ),
                    _StatusBadge(
                      label: 'Cloud Firestore/FCM',
                      active: FirebaseSyncService.instance.isInitialized,
                    ),
                    _StatusBadge(
                      label: 'MedMesh BLE/Wi-Fi',
                      active: MedMeshIntegrationService.instance.isInitialized,
                    ),
                    _StatusBadge(
                      label: 'Teammate 1 ESP32',
                      active: espConnected,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder<bool>(
                      valueListenable: bridge.emulatorNotifier,
                      builder: (_, emu, __) {
                        return SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Realistic ESP32 Hardware Emulator'),
                          subtitle: const Text(
                            'Streams simulated pulse_waveform + doppler_waveform frames',
                          ),
                          value: emu,
                          onChanged: (v) {
                            if (v) {
                              bridge.startEmulator();
                            } else {
                              bridge.stopEmulator();
                            }
                          },
                        );
                      },
                    ),
                    ValueListenableBuilder<Esp32PulseFrame?>(
                      valueListenable: bridge.latestFrameNotifier,
                      builder: (_, frame, __) {
                        if (frame == null) {
                          return const Text(
                            'No ESP32 frame received yet.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.black54),
                          );
                        }
                        return Text(
                          'Latest Frame (${frame.deviceId}): HR ${frame.bpm} BPM • RR ${frame.rrIntervalMs.toStringAsFixed(0)} ms • SQI ${(frame.signalQuality * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => bridge.connectLive(),
                            icon: const Icon(Icons.wifi_tethering_rounded),
                            label: const Text('Connect Live ESP32'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<int>(
                          valueListenable: bridge.offlinePendingCountNotifier,
                          builder: (_, count, __) {
                            return ElevatedButton.icon(
                              onPressed: _flushQueue,
                              icon: const Icon(Icons.sync_rounded),
                              label: Text('Flush Offline ($count)'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _runningScenario
                    ? null
                    : () async {
                        setState(() => _runningScenario = true);
                        final res = await DemoCohortBootstrapper
                            .seedLiveCohortToCloudDb();
                        if (!mounted) return;
                        setState(() {
                          _runningScenario = false;
                          _lastLog = res.message;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(res.message)),
                        );
                      },
                icon: const Icon(Icons.cloud_upload_rounded),
                label: const Text('Seed Live Cohort to Cloud DB'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hackathon Judge End-to-End Scenarios',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _ScenarioButton(
              title: '1. Stealth Preeclampsia Drift',
              subtitle:
                  '+18 mmHg personal BP jump + Kannada headache/vision voice triage',
              color: Colors.deepOrange,
              onTap: _runningScenario ? null : () => _triggerScenario(1),
            ),
            _ScenarioButton(
              title: '2. Severe Maternal Anemia',
              subtitle: 'Hb 6.3 g/dL conjunctiva scan -> IV Iron Sucrose referral',
              color: Colors.red.shade700,
              onTap: _runningScenario ? null : () => _triggerScenario(2),
            ),
            _ScenarioButton(
              title: '3. Occult Postpartum Hemorrhage',
              subtitle:
                  'Compensatory Reserve 26/100 + 620 mL cumulative pad loss',
              color: Colors.purple.shade700,
              onTap: _runningScenario ? null : () => _triggerScenario(3),
            ),
            _ScenarioButton(
              title: '4. Fetal Late Deceleration',
              subtitle:
                  '102 bpm Doppler NST + Agumbe Ghat monsoon ambulance dispatch',
              color: Colors.pink.shade800,
              onTap: _runningScenario ? null : () => _triggerScenario(4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                _lastLog,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final bool active;

  const _StatusBadge({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.tealAccent : Colors.blueGrey;
    return Chip(
      avatar: Icon(
        active ? Icons.check_circle_rounded : Icons.cloud_off_rounded,
        color: color,
        size: 16,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
    );
  }
}

class _ScenarioButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _ScenarioButton({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(Icons.play_arrow_rounded, color: color),
        ),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.send_rounded),
        onTap: onTap,
      ),
    );
  }
}
