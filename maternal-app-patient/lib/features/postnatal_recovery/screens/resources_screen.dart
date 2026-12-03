import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/providers/providers.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/emergency_resource.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';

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
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resourcesAsync = ref.watch(resourcesFutureProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Library'),
        backgroundColor: AppTheme.accentLight,
        centerTitle: false,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.accent,
          tabs: const [
            Tab(text: 'Care Guides', icon: Icon(Icons.menu_book)),
            Tab(text: 'Breathing Grounder', icon: Icon(Icons.air)),
            Tab(text: 'CBT Reframing', icon: Icon(Icons.psychology)),
            Tab(text: 'Crisis Hotline', icon: Icon(Icons.contact_phone)),
          ],
        ),
      ),
      body: resourcesAsync.when(
        data: (resources) {
          final guides = resources.where((r) => r.category == 'Care Guide').toList();
          final cbt = resources.where((r) => r.category == 'CBT Reframing').toList();
          final crisis = resources.where((r) => r.category == 'Crisis Protocol').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCareGuidesTab(guides),
              const _BreathingExerciseTab(),
              _buildCbtTab(cbt),
              _buildCrisisTab(crisis),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading resource library: $err')),
      ),
    );
  }

  Widget _buildCareGuidesTab(List<EmergencyResource> items) {
    if (items.isEmpty) return const Center(child: Text('No care guides available.'));
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.accent),
                ),
                const SizedBox(height: 12),
                Text(
                  item.content,
                  style: const TextStyle(fontSize: 15, height: 1.4, color: AppTheme.darkSlate),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.instructions,
                    style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppTheme.darkSlate),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCbtTab(List<EmergencyResource> items) {
    if (items.isEmpty) return const Center(child: Text('No CBT guides available.'));
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.accent),
                ),
                const SizedBox(height: 8),
                Text(item.content, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 16),
                const Text(
                  'Introspective Practice:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.darkSlate),
                ),
                const SizedBox(height: 8),
                Text(
                  item.instructions,
                  style: const TextStyle(fontSize: 14, height: 1.5, color: AppTheme.darkSlate),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCrisisTab(List<EmergencyResource> items) {
    if (items.isEmpty) return const Center(child: Text('No crisis protocols available.'));
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.red[400]),
                    const SizedBox(width: 8),
                    Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.darkSlate),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.content,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Available Hotlines:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  item.instructions,
                  style: const TextStyle(fontSize: 14, height: 1.6, fontWeight: FontWeight.bold, color: AppTheme.accent),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BreathingExerciseTab extends StatefulWidget {
  const _BreathingExerciseTab();

  @override
  State<_BreathingExerciseTab> createState() => _BreathingExerciseTabState();
}

class _BreathingExerciseTabState extends State<_BreathingExerciseTab> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _circleScaleAnimation;
  
  Timer? _breathingTimer;
  String _currentPhaseText = 'Press Start to Begin';
  String _durationText = '';
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // Initial inhale duration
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

    // 4-7-8 Breathing Cycle
    // Phase 1: Inhale (4 seconds)
    setState(() {
      _currentPhaseText = 'Breathe In...';
      _durationText = 'Inhale deeply through your nose';
    });
    _breathingController.duration = const Duration(seconds: 4);
    _breathingController.forward(from: 0.0);

    _breathingTimer = Timer(const Duration(seconds: 4), () {
      if (!_isActive) return;

      // Phase 2: Hold (7 seconds)
      setState(() {
        _currentPhaseText = 'Hold...';
        _durationText = 'Hold your breath calmly';
      });
      
      _breathingTimer = Timer(const Duration(seconds: 7), () {
        if (!_isActive) return;

        // Phase 3: Exhale (8 seconds)
        setState(() {
          _currentPhaseText = 'Breathe Out...';
          _durationText = 'Exhale fully with a whoosh sound';
        });
        _breathingController.duration = const Duration(seconds: 8);
        _breathingController.reverse(from: 1.0);

        _breathingTimer = Timer(const Duration(seconds: 8), () {
          if (!_isActive) return;

          // Restart cycle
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
      _currentPhaseText = 'Press Start to Begin';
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
            '4-7-8 Grounding Breath',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.darkSlate),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Use this simple breathing exercise to quickly soothe anxiety, regulate heart rate, and ground your mind.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 48),

          // Breathing Circle Animation Area
          Center(
            child: AnimatedBuilder(
              animation: _circleScaleAnimation,
              builder: (context, child) {
                final scale = _circleScaleAnimation.value;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulsating glowing rings
                    Container(
                      width: 240 * scale,
                      height: 240 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accent.withOpacity(0.08),
                        border: Border.all(color: AppTheme.accent.withOpacity(0.2), width: 2),
                      ),
                    ),
                    Container(
                      width: 190 * scale,
                      height: 190 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accent.withOpacity(0.15),
                      ),
                    ),
                    // Inner Circle holding text
                    Container(
                      width: 140,
                      height: 140,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accent,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _currentPhaseText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 48),

          // Action controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isActive)
                ElevatedButton(
                  onPressed: _startBreathingCycle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  ),
                  child: const Text('Start Breathing'),
                )
              else
                ElevatedButton(
                  onPressed: _stopBreathingCycle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  ),
                  child: const Text('Stop / Reset'),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
