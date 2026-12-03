import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/models/epds_assessment.dart';
import '../theme/app_theme.dart';

class LocalCrisisProtocolScreen extends ConsumerStatefulWidget {
  const LocalCrisisProtocolScreen({super.key});

  @override
  ConsumerState<LocalCrisisProtocolScreen> createState() => _LocalCrisisProtocolScreenState();
}

class _LocalCrisisProtocolScreenState extends ConsumerState<LocalCrisisProtocolScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _breathingTimer;
  String _breathDirection = "Begin Audio-Guided Calm";
  bool _isGuideActive = false;
  int _secondsLeft = 4;
  int _cycleCount = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _breathingTimer?.cancel();
    super.dispose();
  }

  void _startBreathingGuide() {
    _breathingTimer?.cancel();
    setState(() {
      _isGuideActive = true;
      _cycleCount = 0;
    });
    _runBreathStep();
  }

  void _runBreathStep() {
    if (!_isGuideActive) return;

    // Phase 1: Inhale (4s)
    setState(() {
      _breathDirection = "Breathe In (4s)\nFeel your chest rise";
      _secondsLeft = 4;
    });
    _pulseController.duration = const Duration(seconds: 4);
    _pulseController.forward(from: 0.0);

    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 1) {
            _secondsLeft--;
          } else {
            timer.cancel();
            _holdStep();
          }
        });
      }
    });
  }

  void _holdStep() {
    // Phase 2: Hold (7s)
    setState(() {
      _breathDirection = "Hold Breath (7s)\nRest in this stillness";
      _secondsLeft = 7;
    });

    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 1) {
            _secondsLeft--;
          } else {
            timer.cancel();
            _exhaleStep();
          }
        });
      }
    });
  }

  void _exhaleStep() {
    // Phase 3: Exhale (8s)
    setState(() {
      _breathDirection = "Release (8s)\nLet all tension float away";
      _secondsLeft = 8;
    });
    _pulseController.duration = const Duration(seconds: 8);
    _pulseController.reverse(from: 1.0);

    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 1) {
            _secondsLeft--;
          } else {
            timer.cancel();
            _cycleCount++;
            if (_cycleCount < 4) {
              _runBreathStep();
            } else {
              _stopBreathingGuide();
            }
          }
        });
      }
    });
  }

  void _stopBreathingGuide() {
    _breathingTimer?.cancel();
    _pulseController.stop();
    setState(() {
      _isGuideActive = false;
      _breathDirection = "Begin Audio-Guided Calm";
      _pulseController.value = 0.0;
    });
  }

  void _unlockAppDemo() async {
    // Save a clean EPDS assessment to unlock the application for demo purposes
    final db = ref.read(databaseServiceProvider);
    final cleanAssessment = EPDSAssessment()
      ..date = DateTime.now()
      ..answers = List.generate(10, (_) => 0)
      ..totalScore = 0
      ..isEmergencyLocked = false;
    
    await db.saveEPDSAssessment(cleanAssessment);
    ref.invalidate(lastEPDSAssessmentProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[950]?.withValues(alpha: 0.15) ?? AppTheme.spaceDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Crisis Alert Header
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red[900]?.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red[400]!, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield, color: Colors.red[300], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'CLINICAL LOCKOUT PROTOCOL ACTIVE',
                        style: TextStyle(
                          color: Colors.red[200],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              Text(
                'You are not alone. Let\'s keep you safe.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.red[200],
                    ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your recent assessment indicates you are experiencing severe distress. Access crisis resources or complete the breathing guide below.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 32),

              // Audio-Guided Breathing Tool
              Card(
                color: AppTheme.surfaceDeep,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.audiotrack, color: AppTheme.lavenderPrimary),
                          SizedBox(width: 10),
                          Text(
                            'Guided Breathing Regulator',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          final scale = _pulseAnimation.value;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 140 * scale,
                                height: 140 * scale,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.lavenderPrimary.withValues(alpha: 0.08),
                                  border: Border.all(color: AppTheme.lavenderPrimary.withValues(alpha: 0.2), width: 1.5),
                                ),
                              ),
                              Container(
                                width: 100,
                                height: 100,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.lavenderPrimary,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _isGuideActive ? '$_secondsLeft s' : 'Play',
                                  style: const TextStyle(
                                    color: AppTheme.spaceDark,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _breathDirection,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.lavenderPrimary),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!_isGuideActive)
                            ElevatedButton.icon(
                              onPressed: _startBreathingGuide,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Start Audio Guide'),
                            )
                          else
                            OutlinedButton.icon(
                              onPressed: _stopBreathingGuide,
                              icon: const Icon(Icons.stop),
                              label: const Text('Stop Guide'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Emergency contacts
              const Text(
                'IMMEDIATE CRISIS CONTACTS (FREE & OFFLINE)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              _buildCrisisCard(
                title: 'National Maternal Mental Health Hotline (US)',
                number: '1-833-TLC-MAMA (1-833-852-6262)',
                subtext: 'Free, confidential 24/7 support. Call or text.',
              ),
              const SizedBox(height: 12),
              _buildCrisisCard(
                title: 'National Suicide & Crisis Lifeline',
                number: '988',
                subtext: 'Call or text 988 anytime.',
              ),
              const SizedBox(height: 12),
              _buildCrisisCard(
                title: 'Crisis Text Line',
                number: 'Text HOME to 741741',
                subtext: 'Connect with a counselor via text.',
              ),
              const SizedBox(height: 24),

              // CBT Grounding Exercice
              const Text(
                'LOCAL GROUNDING STRATEGY',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '5-4-3-2-1 Sensory Grounder',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.lavenderPrimary),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Take a slow breath, look around you, and identify:\n\n'
                        '• 5 things you can SEE (e.g. crib, blanket, clock)\n'
                        '• 4 things you can FEEL (e.g. feet on floor, baby\'s weight)\n'
                        '• 3 things you can HEAR (e.g. fan hum, birds chirping)\n'
                        '• 2 things you can SMELL (e.g. lotion, tea)\n'
                        '• 1 thing you can TASTE (e.g. mint, water)\n\n'
                        'This physically anchors your nervous system in the present moment.',
                        style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textLight),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Retake EPDS button (unlock mechanism for demo / recovery log)
              OutlinedButton(
                onPressed: _unlockAppDemo,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.lavenderPrimary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Simulate Symptom Improvement (Unlock App)'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCrisisCard({
    required String title,
    required String number,
    required String subtext,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textLight),
            ),
            const SizedBox(height: 6),
            Text(
              number,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.sageGreen),
            ),
            const SizedBox(height: 4),
            Text(
              subtext,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
