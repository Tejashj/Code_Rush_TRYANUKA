import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import '../theme/app_theme.dart';

class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aura Resource Library'),
        backgroundColor: AppTheme.spaceDark,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.lavenderPrimary,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.lavenderPrimary,
          tabs: const [
            Tab(text: 'Care Guides', icon: Icon(Icons.chrome_reader_mode)),
            Tab(text: 'AI CBT Reframer', icon: Icon(Icons.psychology)),
            Tab(text: 'Breathing Grounder', icon: Icon(Icons.air)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const _CareGuidesTab(),
          _AiCbtTab(),
          const _BreathingGuideTab(),
        ],
      ),
    );
  }
}

// --- Care Guides Tab ---
class _CareGuidesTab extends StatelessWidget {
  const _CareGuidesTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildGuideCard(
          context,
          'Baby Blues vs. Postpartum Depression (PPD)',
          'It is crucial to understand that emotional shifts are common, but persistent struggle requires clinical support.',
          '• Baby Blues: Affects ~80% of mothers. Starts 2-3 days after birth, resolves within 14 days. Symptoms: weepiness, mild anxiety, fatigue.\n\n'
              '• Postpartum Depression (PPD): Affects ~15% of mothers. Lasts longer than 2 weeks, can start anytime in year 1. Symptoms: severe anxiety, worthlessness, inability to bond with infant.',
          'If symptoms persist beyond 2 weeks, speak with your healthcare provider immediately.',
        ),
        const SizedBox(height: 16),
        _buildGuideCard(
          context,
          'Pelvic Floor & Kegel Core Recovery',
          'Gentle structural exercises to restore pelvic support and build core baseline strength.',
          '1. Find the correct muscles (imagine stopping flow of urine).\n'
              '2. Squeeze and hold for 3-5 seconds.\n'
              '3. Relax for 5 seconds.\n'
              '4. Repeat 10-15 times per session, 3 sessions daily.',
          'Focus on slow, controlled breathing during exercises. Avoid holding your breath.',
        ),
      ],
    );
  }

  Widget _buildGuideCard(BuildContext context, String title, String subtitle, String content, String advice) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.lavenderPrimary),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 16),
            Text(content, style: const TextStyle(fontSize: 14, height: 1.4)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.lavenderPrimary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Advice: $advice',
                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: AppTheme.lavenderPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Network Aware AI CBT Reframer Tab ---
class _AiCbtTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AiCbtTab> createState() => _AiCbtTabState();
}

class _AiCbtTabState extends ConsumerState<_AiCbtTab> {
  final TextEditingController _thoughtController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _thoughtController.dispose();
    super.dispose();
  }

  void _sendThought() {
    final thought = _thoughtController.text.trim();
    if (thought.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': thought});
      _isLoading = true;
      _thoughtController.clear();
    });

    // Simulate AI response stream
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'role': 'ai',
            'text': _generateCbtReframe(thought),
          });
          _isLoading = false;
        });
      }
    });
  }

  String _generateCbtReframe(String thought) {
    // Cognitive reframer algorithm based on keyword mapping
    final lowercase = thought.toLowerCase();
    if (lowercase.contains('tired') || lowercase.contains('sleep') || lowercase.contains('exhaust')) {
      return "I hear how incredibly exhausted you are. Sleep deprivation is an intense physical and mental strain. Reframe: 'Feeling tired does not mean I am failing. I am doing my best in a challenging situation, and resting is an act of care.'";
    }
    if (lowercase.contains('bad mother') || lowercase.contains('fail') || lowercase.contains('ruin')) {
      return "You are holding yourself to an impossible standard. Caring and worrying actually show how deeply you love your baby. Reframe: 'I don't need to be perfect. My baby doesn't need a perfect mother; they need a healthy, present me who accepts help.'";
    }
    return "Thank you for sharing that thought. It is valid to feel overwhelmed. Let's look at this compassionately. Reframe: 'This moment is hard, but it is temporary. I can take it one breath at a time.'";
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: NetworkAwareWrapper(
        isOnline: isOnline,
        onlineChild: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.sageGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.wifi, color: AppTheme.sageGreen, size: 18),
                  SizedBox(width: 8),
                  Text('Secure Connection Active: AI Reframer Ready', style: TextStyle(color: AppTheme.sageGreen, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isUser ? AppTheme.lavenderPrimary : AppTheme.surfaceDeep,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg['text']!,
                        style: TextStyle(
                          color: isUser ? AppTheme.spaceDark : AppTheme.textLight,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _thoughtController,
                    decoration: InputDecoration(
                      hintText: 'Enter an intrusive or anxious thought...',
                      fillColor: AppTheme.surfaceDeep,
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _sendThought,
                  icon: const Icon(Icons.send, color: AppTheme.lavenderPrimary),
                ),
              ],
            )
          ],
        ),
        offlineChild: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.wifi_off, size: 48, color: AppTheme.coralAlert.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            const Text(
              'AI Cognitive Reframer Offline',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textLight),
            ),
            const SizedBox(height: 6),
            const Text(
              'LLM connection requires mobile/wifi. Displaying local static CBT exercises instead.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildStaticCbtCard(
                    'Intrusive: "I am a bad mother because I feel so frustrated."',
                    'Reframed: "Frustration is a normal physiological reaction to sleep deprivation. I am a caring mother who is simply exhausted."',
                  ),
                  const SizedBox(height: 12),
                  _buildStaticCbtCard(
                    'Intrusive: "I will never get my life or body back."',
                    'Reframed: "I am in a high-intensity transition phase. Healing takes time. My life is evolving, and this fatigue is temporary."',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticCbtCard(String errorThought, String reframe) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(errorThought, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.coralAlert)),
            const SizedBox(height: 8),
            Text(reframe, style: const TextStyle(fontSize: 14, color: AppTheme.sageGreen, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// --- Network Aware Wrapper ---
class NetworkAwareWrapper extends StatelessWidget {
  final bool isOnline;
  final Widget onlineChild;
  final Widget offlineChild;

  const NetworkAwareWrapper({
    super.key,
    required this.isOnline,
    required this.onlineChild,
    required this.offlineChild,
  });

  @override
  Widget build(BuildContext context) {
    return isOnline ? onlineChild : offlineChild;
  }
}

// --- Breathing Guide Tab ---
class _BreathingGuideTab extends StatefulWidget {
  const _BreathingGuideTab();

  @override
  State<_BreathingGuideTab> createState() => _BreathingGuideTabState();
}

class _BreathingGuideTabState extends State<_BreathingGuideTab> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _circleScaleAnimation;
  Timer? _breathingTimer;
  String _currentPhaseText = 'Tap Start to Calm';
  String _durationText = '';
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _circleScaleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _breathingTimer?.cancel();
    super.dispose();
  }

  void _startBreathingCycle() {
    _breathingTimer?.cancel();
    setState(() {
      _isActive = true;
    });
    _runCycleStep();
  }

  void _runCycleStep() {
    if (!_isActive) return;

    // Phase 1: Inhale (4s)
    setState(() {
      _currentPhaseText = 'Breathe In...';
      _durationText = 'Inhale quietly through your nose';
    });
    _breathingController.duration = const Duration(seconds: 4);
    _breathingController.forward(from: 0.0);

    _breathingTimer = Timer(const Duration(seconds: 4), () {
      if (!_isActive) return;

      // Phase 2: Hold (7s)
      setState(() {
        _currentPhaseText = 'Hold...';
        _durationText = 'Hold your breath calmly';
      });

      _breathingTimer = Timer(const Duration(seconds: 7), () {
        if (!_isActive) return;

        // Phase 3: Exhale (8s)
        setState(() {
          _currentPhaseText = 'Breathe Out...';
          _durationText = 'Exhale slowly through your mouth';
        });
        _breathingController.duration = const Duration(seconds: 8);
        _breathingController.reverse(from: 1.0);

        _breathingTimer = Timer(const Duration(seconds: 8), () {
          if (!_isActive) return;
          _runCycleStep();
        });
      });
    });
  }

  void _stopBreathingCycle() {
    _breathingTimer?.cancel();
    _breathingController.stop();
    setState(() {
      _isActive = false;
      _currentPhaseText = 'Tap Start to Calm';
      _durationText = '';
      _breathingController.value = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '4-7-8 Breathing Technique',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.textLight),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Calm your sympathetic nervous system, reducing physiological symptoms of stress.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 48),

          // Pulsating Circle Animation
          Center(
            child: AnimatedBuilder(
              animation: _circleScaleAnimation,
              builder: (context, child) {
                final scale = _circleScaleAnimation.value;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 240 * scale,
                      height: 240 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lavenderPrimary.withValues(alpha: 0.08),
                        border: Border.all(color: AppTheme.lavenderPrimary.withValues(alpha: 0.2), width: 1.5),
                      ),
                    ),
                    Container(
                      width: 140,
                      height: 140,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lavenderPrimary,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _currentPhaseText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.spaceDark,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _durationText,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textLight),
          ),
          const SizedBox(height: 48),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isActive)
                ElevatedButton(
                  onPressed: _startBreathingCycle,
                  child: const Text('Start Breathing Cycle'),
                )
              else
                ElevatedButton(
                  onPressed: _stopBreathingCycle,
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coralAlert),
                  child: const Text('Stop / Reset'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
