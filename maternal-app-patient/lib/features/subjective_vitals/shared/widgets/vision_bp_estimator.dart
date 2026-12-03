import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chiguru_app_interface/features/subjective_vitals/core/algorithms/bp_estimation_engine.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/features/providers/vision_history_provider.dart';

/// Callback signature for when the vision assessment produces a BP estimation.
typedef VisionBPCallback = void Function(
  double blurSeverity,
  bool hasScotoma,
  int scotomaCount,
  double photopsiaIntensity,
  bool diplopiaPresent,
  int onsetDurationMinutes,
  BPRiskCategory risk,
  int estimatedSystolic,
  int estimatedDiastolic,
);

class VisionBPEstimator extends ConsumerStatefulWidget {
  final VisionBPCallback onVisionUpdated;

  const VisionBPEstimator({super.key, required this.onVisionUpdated});

  @override
  ConsumerState<VisionBPEstimator> createState() => _VisionBPEstimatorState();
}

class _VisionBPEstimatorState extends ConsumerState<VisionBPEstimator>
    with TickerProviderStateMixin {
  // --- Symptom State ---
  double _blurSeverity = 0.0; // 0.0 – 1.0
  bool _hasScotoma = false;
  int _scotomaCount = 0; // 0–5
  double _photopsiaIntensity = 0.0; // 0.0 – 1.0
  bool _diplopiaPresent = false;
  int _selectedDurationIndex = 0; // Index into _durationOptions

  static const List<int> _durationMinutes = [0, 5, 15, 30, 60];
  static const List<String> _durationLabels = [
    'None',
    '< 5 min',
    '5–15 min',
    '15–30 min',
    '30+ min',
  ];

  static const List<String> _blurLabels = [
    'Clear',
    'Slightly Fuzzy',
    'Blurred Text',
    "Can't Read",
    "Can't See Faces",
  ];

  // --- Animation Controllers ---
  late AnimationController _pulseController;
  late AnimationController _photopsiaController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _photopsiaController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _photopsiaController.dispose();
    super.dispose();
  }

  BPEstimation get _estimation => BPEstimationEngine.estimate(
        blurSeverity: _blurSeverity,
        hasScotoma: _hasScotoma,
        scotomaCount: _scotomaCount,
        photopsiaIntensity: _photopsiaIntensity,
        diplopiaPresent: _diplopiaPresent,
        onsetDurationMinutes: _durationMinutes[_selectedDurationIndex],
      );

  void _notifyParent() {
    final est = _estimation;
    widget.onVisionUpdated(
      _blurSeverity,
      _hasScotoma,
      _scotomaCount,
      _photopsiaIntensity,
      _diplopiaPresent,
      _durationMinutes[_selectedDurationIndex],
      est.risk,
      est.estimatedSystolic,
      est.estimatedDiastolic,
    );
  }

  Color _riskColor(BPRiskCategory risk) {
    switch (risk) {
      case BPRiskCategory.normal:
        return const Color(0xFF00FFCC);
      case BPRiskCategory.elevated:
        return const Color(0xFFFFC30B);
      case BPRiskCategory.severe:
        return const Color(0xFFFF8C00);
      case BPRiskCategory.critical:
        return const Color(0xFFFF007F);
    }
  }

  String _riskLabel(BPRiskCategory risk) {
    switch (risk) {
      case BPRiskCategory.normal:
        return 'NORMAL';
      case BPRiskCategory.elevated:
        return 'ELEVATED';
      case BPRiskCategory.severe:
        return 'SEVERE';
      case BPRiskCategory.critical:
        return 'CRITICAL';
    }
  }

  @override
  Widget build(BuildContext context) {
    final estimation = _estimation;
    final riskCol = _riskColor(estimation.risk);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- Header ---
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility, color: riskCol, size: 22),
            const SizedBox(width: 8),
            const Text(
              'Vision-Based BP Estimation',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Report any visual disturbances to estimate blood pressure risk.',
          style: TextStyle(color: Colors.white60, fontSize: 12),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 20),

        // --- Section A: Interactive Eye Simulator ---
        _buildEyeSimulator(estimation, riskCol),

        const SizedBox(height: 28),

        // --- Section B: Multi-Symptom Inputs ---
        _buildBlurSlider(riskCol),
        const SizedBox(height: 20),
        _buildScotomaInput(),
        const SizedBox(height: 20),
        _buildPhotopsiaSlider(),
        const SizedBox(height: 20),
        _buildDiplopiaToggle(),
        const SizedBox(height: 20),
        _buildDurationPicker(),

        const SizedBox(height: 28),

        // --- Section C: BP Estimation Readout ---
        _buildBPReadout(estimation, riskCol),

        const SizedBox(height: 20),

        // --- Section D: History Timeline ---
        _buildHistoryTimeline(),

        const SizedBox(height: 8),

        // --- Medical Disclaimer ---
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white38, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'This is not a medical diagnostic tool. Always consult your healthcare provider.',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================================================================
  // SECTION A — Eye Simulator
  // ================================================================

  Widget _buildEyeSimulator(BPEstimation estimation, Color riskCol) {
    final blurSigma = _blurSeverity * 12.0;

    return Center(
      child: SizedBox(
        width: 220,
        height: 140,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pulsing glow behind the eye
            if (estimation.risk != BPRiskCategory.normal)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 200 + (_pulseController.value * 20),
                    height: 120 + (_pulseController.value * 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                          color: riskCol.withValues(
                              alpha: 0.15 + _pulseController.value * 0.15),
                          blurRadius: 30 + (_pulseController.value * 20),
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  );
                },
              ),

            // Eye graphic
            CustomPaint(
              size: const Size(200, 110),
              painter: EnhancedEyePainter(
                riskColor: riskCol,
                blurSeverity: _blurSeverity,
                diplopiaPresent: _diplopiaPresent,
              ),
            ),

            // Blur overlay
            if (_blurSeverity > 0)
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                      sigmaX: blurSigma, sigmaY: blurSigma),
                  child: Container(
                    width: 200,
                    height: 110,
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),

            // Scotoma particles
            if (_hasScotoma)
              ..._buildScotomaParticles(),

            // Photopsia (flashing lights)
            if (_photopsiaIntensity > 0)
              ..._buildPhotopsiaFlashes(riskCol),

            // Diplopia ghost
            if (_diplopiaPresent)
              Transform.translate(
                offset: const Offset(12, 6),
                child: Opacity(
                  opacity: 0.3,
                  child: CustomPaint(
                    size: const Size(200, 110),
                    painter: EnhancedEyePainter(
                      riskColor: riskCol.withValues(alpha: 0.3),
                      blurSeverity: _blurSeverity,
                      diplopiaPresent: false,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildScotomaParticles() {
    final count = _scotomaCount.clamp(1, 5);
    final positions = <Offset>[
      const Offset(35, 25),
      const Offset(140, 30),
      const Offset(90, 60),
      const Offset(55, 70),
      const Offset(150, 65),
    ];

    return List.generate(count, (i) {
      return Positioned(
        left: positions[i].dx,
        top: positions[i].dy,
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.7),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        )
            .animate(
                onPlay: (controller) => controller.repeat(),
                key: ValueKey('scotoma_$i'))
            .fadeIn(duration: (800 + i * 200).ms)
            .then(delay: 400.ms)
            .fadeOut(duration: (800 + i * 200).ms),
      );
    });
  }

  List<Widget> _buildPhotopsiaFlashes(Color riskCol) {
    final intensity = _photopsiaIntensity;
    final flashCount = (intensity * 6).ceil().clamp(1, 6);

    return List.generate(flashCount, (i) {
      final angle = (i / flashCount) * 2 * math.pi;
      final radius = 85.0 + (i % 2 == 0 ? 10 : 0);
      final dx = 110 + math.cos(angle) * radius;
      final dy = 70 + math.sin(angle) * radius * 0.6;

      return Positioned(
        left: dx - 6,
        top: dy - 6,
        child: AnimatedBuilder(
          animation: _photopsiaController,
          builder: (context, child) {
            return Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white
                    .withValues(alpha: _photopsiaController.value * intensity),
                boxShadow: [
                  BoxShadow(
                    color: riskCol.withValues(
                        alpha: _photopsiaController.value * 0.6),
                    blurRadius: 12,
                    spreadRadius: 3,
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  // ================================================================
  // SECTION B — Multi-Symptom Inputs
  // ================================================================

  Widget _buildBlurSlider(Color riskCol) {
    final labelIndex =
        (_blurSeverity * (_blurLabels.length - 1)).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.blur_on, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            const Text('Blur Severity',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: riskCol.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: riskCol.withValues(alpha: 0.3)),
              ),
              child: Text(
                _blurLabels[labelIndex],
                style: TextStyle(
                    color: riskCol, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: riskCol,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
            thumbColor: riskCol,
            overlayColor: riskCol.withValues(alpha: 0.2),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: _blurSeverity,
            min: 0.0,
            max: 1.0,
            onChanged: (val) {
              setState(() => _blurSeverity = val);
              _notifyParent();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScotomaInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, color: Colors.white70, size: 16),
            const SizedBox(width: 8),
            const Text('Dark Spots (Scotomas)',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _hasScotoma,
                activeThumbColor: const Color(0xFFFF8C00),
                inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                onChanged: (val) {
                  setState(() {
                    _hasScotoma = val;
                    if (!val) _scotomaCount = 0;
                    if (val && _scotomaCount == 0) _scotomaCount = 1;
                  });
                  _notifyParent();
                },
              ),
            ),
          ],
        ),
        if (_hasScotoma) ...[
          const SizedBox(height: 8),
          const Text('How many spots?',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (i) {
              final count = i + 1;
              final isSelected = _scotomaCount == count;
              return GestureDetector(
                onTap: () {
                  setState(() => _scotomaCount = count);
                  _notifyParent();
                },
                child: AnimatedContainer(
                  duration: 200.ms,
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? const Color(0xFFFF8C00).withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF8C00)
                          : Colors.white.withValues(alpha: 0.15),
                      width: 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color:
                                  const Color(0xFFFF8C00).withValues(alpha: 0.3),
                              blurRadius: 8,
                            )
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      count >= 5 ? '5+' : '$count',
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFFFF8C00)
                            : Colors.white54,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildPhotopsiaSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.flash_on, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            const Text('Flashing Lights (Photopsia)',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Do you see sparkling or flashing lights?',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: const Color(0xFFFFC30B),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
            thumbColor: const Color(0xFFFFC30B),
            overlayColor: const Color(0xFFFFC30B).withValues(alpha: 0.2),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: _photopsiaIntensity,
            min: 0.0,
            max: 1.0,
            onChanged: (val) {
              setState(() => _photopsiaIntensity = val);
              _notifyParent();
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('None',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 10)),
            Text('Intense',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 10)),
          ],
        ),
      ],
    );
  }

  Widget _buildDiplopiaToggle() {
    return Row(
      children: [
        const Icon(Icons.filter_2, color: Colors.white70, size: 18),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Double Vision (Diplopia)',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              Text('Are you seeing things doubled?',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
        Transform.scale(
          scale: 0.85,
          child: Switch(
            value: _diplopiaPresent,
            activeThumbColor: const Color(0xFFFF007F),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
            onChanged: (val) {
              setState(() => _diplopiaPresent = val);
              _notifyParent();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDurationPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.timer_outlined, color: Colors.white70, size: 18),
            SizedBox(width: 8),
            Text('Symptom Duration',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        const Text('How long have you had these symptoms?',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_durationLabels.length, (i) {
            final isSelected = _selectedDurationIndex == i;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedDurationIndex = i);
                _notifyParent();
              },
              child: AnimatedContainer(
                duration: 200.ms,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF00FFCC).withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF00FFCC)
                        : Colors.white.withValues(alpha: 0.12),
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF00FFCC)
                                .withValues(alpha: 0.2),
                            blurRadius: 8,
                          )
                        ]
                      : [],
                ),
                child: Text(
                  _durationLabels[i],
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF00FFCC)
                        : Colors.white60,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ================================================================
  // SECTION C — BP Estimation Readout
  // ================================================================

  Widget _buildBPReadout(BPEstimation estimation, Color riskCol) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            riskCol.withValues(alpha: 0.08),
            riskCol.withValues(alpha: 0.02),
          ],
        ),
        border: Border.all(color: riskCol.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          // BP Gauge
          SizedBox(
            width: 160,
            height: 100,
            child: CustomPaint(
              painter: BPGaugePainter(
                score: estimation.compositeScore,
                riskColor: riskCol,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${estimation.estimatedSystolic}/${estimation.estimatedDiastolic}',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: riskCol,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'mmHg (est.)',
                        style: TextStyle(
                          fontSize: 10,
                          color: riskCol.withValues(alpha: 0.7),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Risk Badge
          AnimatedSwitcher(
            duration: 300.ms,
            child: Container(
              key: ValueKey(estimation.risk),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: riskCol.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: riskCol, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: riskCol.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Text(
                _riskLabel(estimation.risk),
                style: TextStyle(
                  color: riskCol,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Urgency Message
          AnimatedSwitcher(
            duration: 300.ms,
            child: Row(
              key: ValueKey(estimation.urgencyMessage),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(estimation.urgencyEmoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    estimation.urgencyMessage,
                    style: TextStyle(
                      color: riskCol,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SECTION D — History Timeline
  // ================================================================

  Widget _buildHistoryTimeline() {
    final historyAsync = ref.watch(recentVisionHistoryProvider);

    return historyAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (snapshots) {
        if (snapshots.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.timeline, color: Colors.white54, size: 16),
                SizedBox(width: 6),
                Text('Recent Trend',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: CustomPaint(
                size: const Size(double.infinity, 60),
                painter: TrendSparklinePainter(
                  snapshots: snapshots,
                  riskColorFn: _riskColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(snapshots.first.timestamp),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
                ),
                Text(
                  _formatDate(snapshots.last.timestamp),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}';
  }
}

// ================================================================
// Custom Painters
// ================================================================

/// Enhanced eye graphic with risk-aware coloring and diplopia support.
class EnhancedEyePainter extends CustomPainter {
  final Color riskColor;
  final double blurSeverity;
  final bool diplopiaPresent;

  EnhancedEyePainter({
    required this.riskColor,
    required this.blurSeverity,
    required this.diplopiaPresent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final glowPaint = Paint()
      ..color = riskColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    // Eye Outline (Almond Shape)
    final eyePath = Path();
    eyePath.moveTo(0, size.height / 2);
    eyePath.quadraticBezierTo(
        size.width / 2, -size.height * 0.2, size.width, size.height / 2);
    eyePath.quadraticBezierTo(
        size.width / 2, size.height * 1.2, 0, size.height / 2);
    eyePath.close();

    canvas.drawPath(eyePath, glowPaint);
    canvas.drawPath(eyePath, borderPaint);

    // Iris — gradient fill
    final center = Offset(size.width / 2, size.height / 2);
    final irisRadius = size.height * 0.35;

    final irisGradient = RadialGradient(
      colors: [
        riskColor.withValues(alpha: 0.3),
        const Color(0xFF0A0E21),
      ],
    );

    final irisPaint = Paint()
      ..shader = irisGradient.createShader(
          Rect.fromCircle(center: center, radius: irisRadius));

    final irisOutlinePaint = Paint()
      ..color = riskColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, irisRadius, irisPaint);
    canvas.drawCircle(center, irisRadius, irisOutlinePaint);

    // Pupil
    final pupilPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Pupil dilates with severity
    final pupilRadius = size.height * (0.10 + blurSeverity * 0.08);
    canvas.drawCircle(center, pupilRadius, pupilPaint);

    // Light reflection
    final reflectionPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - pupilRadius * 0.4, center.dy - pupilRadius * 0.4),
      pupilRadius * 0.25,
      reflectionPaint,
    );
  }

  @override
  bool shouldRepaint(covariant EnhancedEyePainter oldDelegate) {
    return oldDelegate.riskColor != riskColor ||
        oldDelegate.blurSeverity != blurSeverity ||
        oldDelegate.diplopiaPresent != diplopiaPresent;
  }
}

/// Semicircular gauge for BP estimation.
class BPGaugePainter extends CustomPainter {
  final double score; // 0.0 – 1.0
  final Color riskColor;

  BPGaugePainter({required this.score, required this.riskColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.42;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi, // start at left
      math.pi, // sweep to right
      false,
      bgPaint,
    );

    // Foreground arc (colored)
    final fgPaint = Paint()
      ..color = riskColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * score,
      false,
      fgPaint,
    );

    // Crisp foreground arc (no blur)
    final fgCrispPaint = Paint()
      ..color = riskColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * score,
      false,
      fgCrispPaint,
    );

    // Needle dot at the end of the arc
    final needleAngle = math.pi + (math.pi * score);
    final needleX = center.dx + math.cos(needleAngle) * radius;
    final needleY = center.dy + math.sin(needleAngle) * radius;

    final needlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(needleX, needleY), 6, needlePaint);

    final needleInnerPaint = Paint()
      ..color = riskColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(needleX, needleY), 3, needleInnerPaint);
  }

  @override
  bool shouldRepaint(covariant BPGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.riskColor != riskColor;
  }
}

/// Sparkline painter for historical trend data.
class TrendSparklinePainter extends CustomPainter {
  final List<VisionBPSnapshot> snapshots;
  final Color Function(BPRiskCategory) riskColorFn;

  TrendSparklinePainter({
    required this.snapshots,
    required this.riskColorFn,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (snapshots.length < 2) return;

    final n = snapshots.length;
    final stepX = size.width / (n - 1);
    final maxScore = 1.0;

    final points = <Offset>[];
    for (int i = 0; i < n; i++) {
      final x = i * stepX;
      final y = size.height - (snapshots[i].compositeScore / maxScore * size.height);
      points.add(Offset(x, y));
    }

    // Fill gradient under the line
    final fillPath = Path();
    fillPath.moveTo(0, size.height);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final lastRisk = snapshots.last.risk;
    final lineColor = riskColorFn(lastRisk);

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.2),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Draw the line
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // Draw dots at each data point
    for (int i = 0; i < points.length; i++) {
      final dotColor = riskColorFn(snapshots[i].risk);
      final dotPaint = Paint()
        ..color = dotColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(points[i], 3.5, dotPaint);

      final dotBorder = Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      canvas.drawCircle(points[i], 3.5, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant TrendSparklinePainter oldDelegate) => true;
}
