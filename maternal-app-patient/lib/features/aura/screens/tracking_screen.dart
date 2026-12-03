import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/models/daily_log.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/widgets/pain_mapping_widget.dart';
import '../theme/app_theme.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  int _hydrationLevel = 4;
  bool _pelvicCompleted = false;
  double _maternalSleep = 7.0;
  double _infantSleep = 12.0;
  double _moodScore = 5.0;
  String _painPointsJson = '[]';
  final TextEditingController _notesController = TextEditingController();
  bool _isInitialized = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double _calculateSleepDebt(double maternalSleep) {
    // Normal required baseline is 8 hours of sleep. Debt = 8.0 - actual
    final debt = 8.0 - maternalSleep;
    return debt > 0 ? debt : 0.0;
  }

  void _saveLog() async {
    final db = ref.read(databaseServiceProvider);
    
    final log = DailyLog()
      ..date = DateTime.now()
      ..moodScore = _moodScore.toInt()
      ..hydrationLevel = _hydrationLevel
      ..pelvicFloorRepsCompleted = _pelvicCompleted
      ..maternalSleepHours = _maternalSleep
      ..infantSleepHours = _infantSleep
      ..sleepDebt = _calculateSleepDebt(_maternalSleep)
      ..painPointsJson = _painPointsJson
      ..behavioralNotes = _notesController.text;

    try {
      await db.saveDailyLog(log);
      
      ref.invalidate(todayLogProvider);
      ref.invalidate(logsStreamProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.spaceDark),
              SizedBox(width: 8),
              Text('Offline tracking entry saved successfully!'),
            ],
          ),
          backgroundColor: AppTheme.sageGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );

      ref.read(auraTabIndexProvider.notifier).state = 0;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save log: $e'),
          backgroundColor: AppTheme.coralAlert,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayLogAsync = ref.watch(todayLogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Health Metrics'),
        backgroundColor: AppTheme.spaceDark,
      ),
      body: todayLogAsync.when(
        data: (log) {
          // Pre-populate today's log if it exists
          if (!_isInitialized) {
            if (log != null) {
              _hydrationLevel = log.hydrationLevel;
              _pelvicCompleted = log.pelvicFloorRepsCompleted;
              _maternalSleep = log.maternalSleepHours;
              _infantSleep = log.infantSleepHours;
              _moodScore = log.moodScore.toDouble();
              _painPointsJson = log.painPointsJson;
              _notesController.text = log.behavioralNotes;
            }
            _isInitialized = true;
          }

          final sleepDebt = _calculateSleepDebt(_maternalSleep);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cryptographic warning
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDeep,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF28253B)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: AppTheme.lavenderPrimary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'AES-256 local database encryption active. Your biometric indicators are secure.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Sleep Blocks & Debt
                _buildHeader('Sleep Block tracking', Icons.airline_seat_flat_outlined),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Maternal Sleep Slider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Maternal Sleep: ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('${_maternalSleep.toStringAsFixed(1)} hrs', style: const TextStyle(color: AppTheme.lavenderPrimary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Slider(
                          value: _maternalSleep,
                          min: 0,
                          max: 16,
                          divisions: 32,
                          label: '${_maternalSleep}h',
                          onChanged: (val) => setState(() => _maternalSleep = val),
                        ),

                        // Infant Sleep Slider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Infant Sleep: ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('${_infantSleep.toStringAsFixed(1)} hrs', style: const TextStyle(color: AppTheme.lavenderPrimary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Slider(
                          value: _infantSleep,
                          min: 0,
                          max: 24,
                          divisions: 48,
                          label: '${_infantSleep}h',
                          onChanged: (val) => setState(() => _infantSleep = val),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: sleepDebt > 2.0 
                                ? AppTheme.coralAlert.withValues(alpha: 0.1) 
                                : AppTheme.sageGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Calculated Sleep Debt:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(
                                '${sleepDebt.toStringAsFixed(1)} hours',
                                style: TextStyle(
                                  color: sleepDebt > 2.0 ? AppTheme.coralAlert : AppTheme.sageGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Mood Tracker (1-10)
                _buildHeader('Mood & Emotional State', Icons.sentiment_satisfied),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    child: Column(
                      children: [
                        Slider(
                          value: _moodScore,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: _moodScore.toInt().toString(),
                          onChanged: (val) => setState(() => _moodScore = val),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('1 - Overwhelmed', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                            Text('${_moodScore.toInt()}/10', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text('10 - Calm & Stable', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Pain mapping
                _buildHeader('Biomechanics & Pain Mapping', Icons.accessibility_new),
                PainMappingWidget(
                  initialPainPointsJson: _painPointsJson,
                  onChanged: (json) {
                    _painPointsJson = json;
                  },
                ),
                const SizedBox(height: 24),

                // Hydration
                _buildHeader('Biochemical & Nutrient Cycles', Icons.water_drop_outlined),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: _hydrationLevel > 0 
                                  ? () => setState(() => _hydrationLevel--) 
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline, size: 28),
                            ),
                            Text('$_hydrationLevel', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            IconButton(
                              onPressed: () => setState(() => _hydrationLevel++),
                              icon: const Icon(Icons.add_circle_outline, size: 28),
                            ),
                          ],
                        ),
                        const Text('cups of fluid', style: TextStyle(color: AppTheme.textMuted)),
                        Icon(Icons.local_drink, color: _hydrationLevel >= 8 ? AppTheme.sageGreen : AppTheme.lavenderPrimary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Pelvic Floor completed
                Card(
                  child: SwitchListTile(
                    title: const Text('Kegel Exercises Completed', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Track progressive core muscle recovery'),
                    value: _pelvicCompleted,
                    onChanged: (val) => setState(() => _pelvicCompleted = val),
                    secondary: Icon(
                      Icons.fitness_center,
                      color: _pelvicCompleted ? AppTheme.sageGreen : AppTheme.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Notes
                _buildHeader('Behavioral & Environmental Notes', Icons.notes),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Record nursing cycles, meals, or infant symptoms...',
                    fillColor: AppTheme.surfaceDeep,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.lavenderPrimary, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _saveLog,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Save Local Metrics', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.lavenderPrimary, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }
}
