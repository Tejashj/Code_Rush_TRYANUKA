import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/daily_log.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/providers/providers.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  double _moodScore = 5.0;
  double _sleepHours = 7.0;
  int _hydrationLevel = 4;
  bool _pelvicFloorCompleted = false;
  final TextEditingController _notesController = TextEditingController();
  bool _isInitialized = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _saveLog() async {
    final db = ref.read(databaseServiceProvider);
    
    final log = DailyLog()
      ..date = DateTime.now()
      ..moodScore = _moodScore.toInt()
      ..sleepHours = _sleepHours
      ..hydrationLevel = _hydrationLevel
      ..pelvicFloorRepsCompleted = _pelvicFloorCompleted
      ..behavioralNotes = _notesController.text;

    try {
      await db.saveDailyLog(log);
      
      // Invalidate providers to force ui updates
      ref.invalidate(todayLogProvider);
      ref.invalidate(logsStreamProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Recovery log saved successfully!'),
            ],
          ),
          backgroundColor: AppTheme.tealAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save log: $e'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayLogAsync = ref.watch(todayLogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Recovery'),
        backgroundColor: AppTheme.accentLight,
        centerTitle: false,
      ),
      body: todayLogAsync.when(
        data: (log) {
          // Pre-populate if not initialized yet
          if (!_isInitialized) {
            if (log != null) {
              _moodScore = log.moodScore.toDouble();
              _sleepHours = log.sleepHours;
              _hydrationLevel = log.hydrationLevel;
              _pelvicFloorCompleted = log.pelvicFloorRepsCompleted;
              _notesController.text = log.behavioralNotes;
            }
            _isInitialized = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.accentLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline, color: AppTheme.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          log != null 
                              ? 'Editing today\'s log. Data remains strictly offline.'
                              : 'All wellness data is stored locally and securely on your device.',
                          style: const TextStyle(fontSize: 13, color: AppTheme.darkSlate),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Mood Tracker (1-10)
                _buildSectionHeader(
                  title: 'Mood & Emotional Score',
                  subtitle: 'How is your mental state? (1 = Low/Overwhelmed, 10 = Great/Calm)',
                  icon: Icons.sentiment_satisfied,
                ),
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
                            const Text('1 - Overwhelmed', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                            Text('${_moodScore.toInt()}/10', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text('10 - Rested & Calm', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Sleep Hours (0-16)
                _buildSectionHeader(
                  title: 'Sleep Duration',
                  subtitle: 'Include nightly sleep and daytime rest windows.',
                  icon: Icons.nightlight_round,
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    child: Column(
                      children: [
                        Slider(
                          value: _sleepHours,
                          min: 0,
                          max: 16,
                          divisions: 32,
                          label: '${_sleepHours.toStringAsFixed(1)}h',
                          onChanged: (val) => setState(() => _sleepHours = val),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('0 hours', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                            Text('${_sleepHours.toStringAsFixed(1)} hours', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text('16 hours', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Hydration Tracker (cups)
                _buildSectionHeader(
                  title: 'Hydration Level',
                  subtitle: 'Optimal hydration supports recovery and lactation.',
                  icon: Icons.local_drink,
                ),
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
                              icon: const Icon(Icons.remove_circle_outline, size: 32),
                              color: AppTheme.accent,
                            ),
                            Text(
                              '$_hydrationLevel',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _hydrationLevel++),
                              icon: const Icon(Icons.add_circle_outline, size: 32),
                              color: AppTheme.accent,
                            ),
                          ],
                        ),
                        const Text(
                          'glasses/cups',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                        Icon(
                          Icons.water_drop,
                          size: 32,
                          color: _hydrationLevel >= 8 ? Colors.blue : Colors.lightBlue[200],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Pelvic Floor Exercises Toggle
                _buildSectionHeader(
                  title: 'Pelvic Floor Recovery',
                  subtitle: 'Track completion of Kegel reps or pelvic alignment work.',
                  icon: Icons.fitness_center,
                ),
                Card(
                  child: SwitchListTile(
                    title: const Text('Kegels Completed Today', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Helps rebuild core stability and support recovery'),
                    value: _pelvicFloorCompleted,
                    onChanged: (val) => setState(() => _pelvicFloorCompleted = val),
                    secondary: Icon(
                      Icons.check_circle_outline, 
                      color: _pelvicFloorCompleted ? AppTheme.tealAccent : AppTheme.textSecondary,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Behavioral Notes
                _buildSectionHeader(
                  title: 'Behavioral & Nutrition Notes',
                  subtitle: 'Note meals eaten, physical symptoms, or emotional triggers.',
                  icon: Icons.notes,
                ),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'E.g., Meals: Breakfast and dinner completed. Walked for 10 minutes. Felt fatigued around 3 PM.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _saveLog,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Save Daily Log', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading today\'s log: $err')),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.accent, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkSlate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
