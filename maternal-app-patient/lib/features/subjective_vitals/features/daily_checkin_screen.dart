import 'dart:async';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/kick_contraction/presentation/screens/kick_contraction_screen.dart';
import 'package:chiguru_app_interface/features/voice_triage/presentation/widgets/voice_triage_sheet.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chiguru_app_interface/features/subjective_vitals/core/bridge/biometric_stream_manager.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/contraction_timer.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/headache_locator.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/hydration_color_picker.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/vision_bp_estimator.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/edema_tracker.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/glass_card.dart';

class DailyCheckinScreen extends ConsumerStatefulWidget {
  const DailyCheckinScreen({super.key});

  @override
  ConsumerState<DailyCheckinScreen> createState() => _DailyCheckinScreenState();
}

class _DailyCheckinScreenState extends ConsumerState<DailyCheckinScreen> {
  // Sensory Vitals State
  HeadacheLocation _headacheLocation = HeadacheLocation.none;
  double _airHunger = 1.0;
  
  // Excretory Vitals State
  Color _hydrationColor = const Color(0xFFFFFDD0);

  // Intuition Index State
  double _senseOfWrongness = 1.0;
  double _nestingSurge = 1.0;
  
  // Advanced Preeclampsia Vitals
  double _blurSeverity = 0.0;
  bool _hasScotoma = false;
  int _scotomaCount = 0;
  double _photopsiaIntensity = 0.0;
  bool _diplopiaPresent = false;
  int _onsetDurationMinutes = 0;
  BPRiskCategory _estimatedRisk = BPRiskCategory.normal;
  int _estimatedSystolic = 110;
  int _estimatedDiastolic = 70;
  PittingDepth _pittingDepth = PittingDepth.none;

  void _submitCheckIn() async {
    final streamManager = ref.read(biometricStreamProvider);
    
    // 1. Submit Sensory Data
    await streamManager.submitSensory(
      visualField: [],
      headacheLocation: _headacheLocation,
      airHungerScore: _airHunger.toInt(),
    );

    // 2. Submit Excretory Data
    await streamManager.submitExcretory(
      hydrationHue: _hydrationColor.value,
      tactile: FluidTactile.thinWatery,
    );

    // 3. Submit Intuition Data
    await streamManager.submitIntuition(
      wrongnessScore: _senseOfWrongness.toInt(),
      nestingScore: _nestingSurge.toInt(),
    );

    // 4. Submit Preeclampsia Vitals
    await streamManager.submitVisionBP(
      blurSeverity: _blurSeverity,
      hasScotoma: _hasScotoma,
      scotomaCount: _scotomaCount,
      photopsiaIntensity: _photopsiaIntensity,
      diplopiaPresent: _diplopiaPresent,
      onsetDurationMinutes: _onsetDurationMinutes,
      risk: _estimatedRisk,
      estimatedSystolic: _estimatedSystolic,
      estimatedDiastolic: _estimatedDiastolic,
    );
    await streamManager.submitEdema(
      depth: _pittingDepth,
    );

    // Sync unified subjective check-in to Supabase & Firebase if severe/critical
    final severity = switch (_estimatedRisk) {
      BPRiskCategory.critical => RiskSeverity.critical,
      BPRiskCategory.severe => RiskSeverity.high,
      BPRiskCategory.elevated => RiskSeverity.moderate,
      BPRiskCategory.normal => RiskSeverity.low,
    };
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    unawaited(
      SupabaseClinicalSyncService.instance.syncSubjectiveCheckin(
        SubjectiveCheckin(
          id: 'subj_${DateTime.now().millisecondsSinceEpoch}',
          patientId: patientId,
          recordedByUserId: LocalAuthService.currentUserId,
          headacheLocation: _headacheLocation.name,
          airHungerScore: _airHunger.toInt(),
          hydrationColorHex: _hydrationColor.toARGB32(),
          wrongnessScore: _senseOfWrongness.toInt(),
          nestingScore: _nestingSurge.toInt(),
          blurSeverity: _blurSeverity,
          hasScotoma: _hasScotoma,
          scotomaCount: _scotomaCount,
          photopsiaIntensity: _photopsiaIntensity,
          diplopiaPresent: _diplopiaPresent,
          onsetDurationMinutes: _onsetDurationMinutes,
          estimatedSystolic: _estimatedSystolic,
          estimatedDiastolic: _estimatedDiastolic,
          pittingEdemaDepth: _pittingDepth.name,
          severity: severity,
          recordedAt: DateTime.now().toUtc(),
        ),
      ),
    );
    if (severity == RiskSeverity.critical || severity == RiskSeverity.high) {
      unawaited(
        FirebaseSyncService.instance.broadcastLiveAlert(
          MedMeshEmergencyPacket(
            alertId: 'subj_sos_${DateTime.now().millisecondsSinceEpoch}',
            patientId: patientId,
            recordedByUserId: LocalAuthService.currentUserId,
            district: LocalAuthService.activePatientDistrict,
            deviceId: 'subjective_vitals',
            alertType: 'PREECLAMPSIA_VISION_RISK',
            riskScore: severity == RiskSeverity.critical ? 90.0 : 65.0,
            severity: severity,
            priorityTier: severity.priorityTier,
            systolicBp: _estimatedSystolic.toDouble(),
            diastolicBp: _estimatedDiastolic.toDouble(),
            notes: 'Subjective Preeclampsia Vision Check-in Alert (Est. BP $_estimatedSystolic/$_estimatedDiastolic)',
            recordedAt: DateTime.now().toUtc(),
          ),
        ),
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vitals Logged Successfully!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF00FFCC).withValues(alpha: 0.8),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'voice_triage_checkin_fab',
        onPressed: () => showVoiceTriageSheet(
          context,
          onCheckinSaved: (result) {
            final chk = result.autoFilledCheckin;
            if (chk == null || !mounted) return;
            setState(() {
              _headacheLocation = switch (chk.headacheLocation) {
                'baseOfNeck' => HeadacheLocation.baseOfNeck,
                'forehead' => HeadacheLocation.forehead,
                _ => HeadacheLocation.none,
              };
              _airHunger = chk.airHungerScore.toDouble();
              _blurSeverity = chk.blurSeverity;
              _hasScotoma = chk.hasScotoma;
              _scotomaCount = chk.scotomaCount;
              _photopsiaIntensity = chk.photopsiaIntensity;
              _estimatedSystolic = chk.estimatedSystolic;
              _estimatedDiastolic = chk.estimatedDiastolic;
              _pittingDepth = switch (chk.pittingEdemaDepth) {
                'severe8mm' => PittingDepth.severe8mm,
                'moderate4mm' => PittingDepth.moderate4mm,
                'mild2mm' => PittingDepth.mild2mm,
                _ => PittingDepth.none,
              };
            });
          },
        ),
        icon: const Icon(Icons.mic_rounded),
        label: const Text('Voice Triage'),
      ),
      appBar: AppBar(
        title: const Text('Subjective Vitals', style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1.2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A0E21),
              Color(0xFF1D1E33),
              Color(0xFF0A0E21),
            ],
          )
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AshaCohortBanner(),
                // 1. Headache Locator
                GlassCard(
                  child: HeadacheLocator(
                    onLocationSelected: (loc) => _headacheLocation = loc,
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 24),

                // 2. Hydration Color Picker
                GlassCard(
                  child: HydrationColorPicker(
                    onColorSelected: (color) => _hydrationColor = color,
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 24),

                // 3. Contraction Timer
                GlassCard(
                  child: ContractionTimer(
                    onContractionLogged: (duration, freq) {
                      ref.read(biometricStreamProvider).submitPainProfile(
                        category: PainCategory.bandLikeSqueezing,
                        durationMs: duration,
                        frequencyMs: freq,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Contraction Logged!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          backgroundColor: const Color(0xFFFF007F).withValues(alpha: 0.8),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      );
                    },
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KickContractionScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.sensors_rounded, color: Colors.cyanAccent),
                  label: const Text(
                    'Auto-Detect Kicks & Contractions (Accelerometer TCN)',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                
                const SizedBox(height: 24),

                // 4. Vision-Based BP Estimator
                GlassCard(
                  child: VisionBPEstimator(
                    onVisionUpdated: (blur, scotoma, scotomaCount, photopsia, diplopia, durationMin, risk, systolic, diastolic) {
                      _blurSeverity = blur;
                      _hasScotoma = scotoma;
                      _scotomaCount = scotomaCount;
                      _photopsiaIntensity = photopsia;
                      _diplopiaPresent = diplopia;
                      _onsetDurationMinutes = durationMin;
                      _estimatedRisk = risk;
                      _estimatedSystolic = systolic;
                      _estimatedDiastolic = diastolic;
                    },
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 24),
                
                // 5. Pitting Edema Tracker
                GlassCard(
                  child: EdemaTracker(
                    onEdemaUpdated: (depth) => _pittingDepth = depth,
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 350.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 24),

                // 6. Intuition Index
                GlassCard(
                  child: Column(
                    children: [
                      const Text(
                        'Intuition Index', 
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                          color: Colors.white,
                        )
                      ),
                      const SizedBox(height: 24),
                      const Text('Sense of Wrongness (Anxiety without pain)', style: TextStyle(color: Colors.white70)),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: const Color(0xFFFF007F),
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                          thumbColor: const Color(0xFFFF007F),
                          overlayColor: const Color(0xFFFF007F).withValues(alpha: 0.2),
                          trackHeight: 6,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                        ),
                        child: Slider(
                          value: _senseOfWrongness,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: _senseOfWrongness.round().toString(),
                          onChanged: (val) => setState(() => _senseOfWrongness = val),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Nesting Surge (Energy Spike)', style: TextStyle(color: Colors.white70)),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: const Color(0xFF00FFCC),
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                          thumbColor: const Color(0xFF00FFCC),
                          overlayColor: const Color(0xFF00FFCC).withValues(alpha: 0.2),
                          trackHeight: 6,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                        ),
                        child: Slider(
                          value: _nestingSurge,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: _nestingSurge.round().toString(),
                          onChanged: (val) => setState(() => _nestingSurge = val),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 400.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 40),
                
                // Submit Button
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00FFCC), Color(0xFF00997A)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00FFCC).withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      )
                    ]
                  ),
                  child: ElevatedButton(
                    onPressed: _submitCheckIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text(
                      'LOG VITALS',
                      style: TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.w900, 
                        letterSpacing: 2,
                        color: Color(0xFF0A0E21)
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
