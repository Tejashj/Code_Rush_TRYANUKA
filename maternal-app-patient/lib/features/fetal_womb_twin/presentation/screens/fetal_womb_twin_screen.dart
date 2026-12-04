import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/user_digital_twin_repository.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/widgets/fetal_womb_3d_viewport.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/services/fetal_womb_twin_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// 4D Longitudinal Fetal & Womb Digital Twin Screen with interactive 3D
/// viewport, Gestational Time-Travel Scrubber, and What-If Treatment Simulator.
class FetalWombTwinScreen extends StatefulWidget {
  const FetalWombTwinScreen({super.key});

  @override
  State<FetalWombTwinScreen> createState() => _FetalWombTwinScreenState();
}

class _FetalWombTwinScreenState extends State<FetalWombTwinScreen> {
  List<FetalWombTwinSnapshot> _timeline = [];
  Fetal4DState? _fetal4DState;
  int _selectedIndex = 0;
  double _uterineOpacity = 0.35;
  bool _showHealthyGhost = false;
  bool _simulateTreatment = false;
  bool _loading = true;
  bool _playing = false;
  Timer? _playTimer;

  String get _patientId =>
      LocalAuthService.effectivePatientId ?? 'pat_lakshmi_bai';

  @override
  void initState() {
    super.initState();
    UserDigitalTwinRepository.instance.addListener(_onRepoUpdate);
    UserDigitalTwinRepository.instance.bindUser(_patientId);
    _loadTimeline();
  }

  @override
  void dispose() {
    UserDigitalTwinRepository.instance.removeListener(_onRepoUpdate);
    _playTimer?.cancel();
    super.dispose();
  }

  void _onRepoUpdate() {
    if (!mounted) return;
    final state = UserDigitalTwinRepository.instance.fetalStateFor(_patientId);
    if (state != null && !_simulateTreatment) {
      setState(() {
        _fetal4DState = state;
        if (state.timeline.isNotEmpty) {
          _timeline = state.timeline;
          _selectedIndex = state.timeline.length >= 2
              ? state.timeline.length - 2
              : (state.timeline.length - 1).clamp(0, 99);
        }
      });
    }
  }

  Future<void> _loadTimeline() async {
    setState(() => _loading = true);
    final timeline =
        await FetalWombTwinEngine.instance.reconstructTimelineForPatient(
      patientId: _patientId,
      simulateTreatment: _simulateTreatment,
    );
    if (!mounted) return;
    setState(() {
      _timeline = timeline;
      // Default to current gestational week (just before +72h projected state)
      _selectedIndex =
          timeline.length >= 2 ? timeline.length - 2 : (timeline.length - 1).clamp(0, 99);
      _loading = false;
    });
  }

  void _togglePlay() {
    if (_playing) {
      _playTimer?.cancel();
      setState(() => _playing = false);
      return;
    }
    if (_timeline.length < 2) return;
    setState(() => _playing = true);
    _playTimer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (!mounted) return;
      setState(() {
        _selectedIndex = (_selectedIndex + 1) % _timeline.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final snap = _timeline.isNotEmpty
        ? _timeline[_selectedIndex.clamp(0, _timeline.length - 1)]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('4D Fetal & Womb Digital Twin'),
        actions: [
          IconButton(
            tooltip: 'Recompute & Sync',
            icon: const Icon(Icons.sync_rounded),
            onPressed: _loadTimeline,
          ),
        ],
      ),
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      body: _loading || snap == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AshaCohortBanner(),
                  if (_fetal4DState != null) ...[
                    const SizedBox(height: 8),
                    _buildUserSyncBadge(_fetal4DState!),
                  ],
                  const SizedBox(height: 10),
                  FetalWomb3DViewport(
                    snapshot: snap,
                    uterineOpacity: _uterineOpacity,
                    showHealthyGhost: _showHealthyGhost,
                  ),
                  const SizedBox(height: 14),
                  _buildTimeTravelCard(snap),
                  const SizedBox(height: 12),
                  _buildViewportControlsCard(),
                  const SizedBox(height: 12),
                  _buildBiometricGrid(snap),
                  const SizedBox(height: 12),
                  _buildClinicalNotesCard(snap),
                ],
              ),
            ),
    );
  }

  Widget _buildUserSyncBadge(Fetal4DState state) {
    final synced = state.syncedWithUserRecord;
    final color = synced ? AppColors.riskNormal : AppColors.riskWatch;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            synced ? Icons.verified_rounded : Icons.schedule_rounded,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${synced ? "Synced with User Record" : "Gestational Baseline Reference"}  •  '
              'W${state.gestationalWeek} • ${state.fetalPresentation} • '
              'FHR ${state.fhrBpm.toStringAsFixed(0)} bpm • '
              'Kicks ${state.kickRatePerHr.toStringAsFixed(1)}/hr',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTravelCard(FetalWombTwinSnapshot snap) {
    final maxIdx = (_timeline.length - 1).clamp(1, 99);
    final label = snap.isProjectedForecast
        ? '+72h Forecast (W${snap.gestationalWeeks})'
        : 'Week ${snap.gestationalWeeks}';

    return Container(
      padding: const EdgeInsets.all(14),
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
              const Icon(Icons.timeline_rounded,
                  size: 18, color: AppColors.tealAccent),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Gestational Time-Travel Scrubber',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: snap.isProjectedForecast
                      ? Colors.amber.shade100
                      : AppColors.tealLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: snap.isProjectedForecast
                        ? Colors.amber.shade900
                        : AppColors.tealAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _togglePlay,
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                tooltip: _playing ? 'Pause Timeline' : 'Replay Trimesters',
              ),
              Expanded(
                child: Slider(
                  value: _selectedIndex.toDouble(),
                  min: 0,
                  max: maxIdx.toDouble(),
                  divisions: maxIdx,
                  label: label,
                  onChanged: (v) {
                    setState(() => _selectedIndex = v.round());
                  },
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Week ${_timeline.first.gestationalWeeks}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              Text('Current W${_timeline[_timeline.length >= 2 ? _timeline.length - 2 : 0].gestationalWeeks}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const Text('+72h Forecast',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewportControlsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.opacity_rounded,
                  size: 18, color: AppColors.accent),
              const SizedBox(width: 8),
              const Text(
                'Uterine X-Ray Opacity',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Expanded(
                child: Slider(
                  value: _uterineOpacity,
                  min: 0.1,
                  max: 0.9,
                  onChanged: (v) => setState(() => _uterineOpacity = v),
                ),
              ),
              Text('${(_uterineOpacity * 100).round()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              'Show Healthy Reference Ghost',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: const Text(
              'Overlays 50th-percentile INTERGROWTH-21st envelope',
              style: TextStyle(fontSize: 11.5),
            ),
            value: _showHealthyGhost,
            onChanged: (v) => setState(() => _showHealthyGhost = v),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              'What-If Treatment Simulator',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: const Text(
              'Simulates normalizing maternal BP & Hb to restore perfusion',
              style: TextStyle(fontSize: 11.5),
            ),
            value: _simulateTreatment,
            onChanged: (v) {
              setState(() => _simulateTreatment = v);
              _loadTimeline();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBiometricGrid(FetalWombTwinSnapshot snap) {
    final cards = [
      ('EFW', '${snap.estimatedFetalWeightGrams.toStringAsFixed(0)} g',
          Icons.monitor_weight_outlined, AppColors.primary),
      ('Growth %ile', '${snap.growthPercentile.toStringAsFixed(0)}th',
          Icons.show_chart_rounded, AppColors.accent),
      ('FHR', '${snap.fetalHeartRateBpm.toStringAsFixed(0)} BPM',
          Icons.favorite_border_rounded, AppColors.roseAccent),
      ('Perfusion', '${snap.placentalPerfusionScore.toStringAsFixed(0)}%',
          Icons.water_drop_outlined, AppColors.tealAccent),
      ('AFI', '${snap.amnioticFluidIndexCm.toStringAsFixed(1)} cm',
          Icons.waves_rounded, Colors.indigo),
      ('BPD / FL',
          '${snap.biparietalDiameterMm.toStringAsFixed(0)} / ${snap.femurLengthMm.toStringAsFixed(0)} mm',
          Icons.straighten_rounded, Colors.deepPurple),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (_, i) {
        final (title, val, icon, color) = cards[i];
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(height: 4),
              Text(
                val,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildClinicalNotesCard(FetalWombTwinSnapshot snap) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hadlock Biometry: HC ${snap.headCircumferenceMm.toStringAsFixed(0)} mm · AC ${snap.abdominalCircumferenceMm.toStringAsFixed(0)} mm · Tone ${snap.uterineToneState.dbValue}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            snap.clinicalStageNotes,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.darkSlate,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
