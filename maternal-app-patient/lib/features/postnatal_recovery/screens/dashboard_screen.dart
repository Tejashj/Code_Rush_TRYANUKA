import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/providers/providers.dart';
import 'tracking_screen.dart';
import 'resources_screen.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';
import 'package:chiguru_app_interface/features/blood_loss_screener/presentation/screens/blood_loss_screener_screen.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/presentation/screens/postnatal_vision_screener_screen.dart';
import 'package:chiguru_app_interface/features/pph_shock/presentation/screens/pph_shock_monitor_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _showImmediateSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ImmediateSupportBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayLogAsync = ref.watch(todayLogProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Calming header
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            actions: [
              IconButton(
                tooltip: 'Pad Blood-Loss Screener',
                icon: const Icon(Icons.opacity_rounded, color: Colors.pinkAccent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BloodLossScreenerScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Jaundice & Incision Vision',
                icon: const Icon(Icons.child_care_rounded, color: Colors.amber),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PostnatalVisionScreenerScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Pre-Crash PPH Shock Monitor',
                icon: const Icon(Icons.emergency_outlined, color: Colors.redAccent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PphShockMonitorScreen(),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Postnatal Recovery',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.darkSlate,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              background: Container(
                color: AppTheme.accentLight,
              ),
            ),
          ),
          
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Welcome / Support card
                Card(
                  color: AppTheme.accentLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome back',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Be gentle with yourself today. Every small step is part of your healing journey.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.darkSlate,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Log Status Card
                todayLogAsync.when(
                  data: (log) {
                    final logged = log != null;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Today's Status",
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: logged
                                        ? AppTheme.tealAccent.withOpacity(0.15)
                                        : Colors.amber.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    logged ? 'Logged' : 'Pending',
                                    style: TextStyle(
                                      color: logged
                                          ? AppTheme.tealAccent
                                          : Colors.orange[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (logged) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _StatusIcon(
                                    icon: Icons.sentiment_satisfied_alt,
                                    label: 'Mood',
                                    value: '${log.moodScore}/10',
                                    color: AppTheme.accent,
                                  ),
                                  _StatusIcon(
                                    icon: Icons.nightlight_round,
                                    label: 'Sleep',
                                    value: '${log.sleepHours} hrs',
                                    color: Colors.blueAccent,
                                  ),
                                  _StatusIcon(
                                    icon: Icons.local_drink,
                                    label: 'Water',
                                    value: '${log.hydrationLevel} cups',
                                    color: Colors.lightBlue,
                                  ),
                                  _StatusIcon(
                                    icon: Icons.fitness_center,
                                    label: 'Kegel',
                                    value: log.pelvicFloorRepsCompleted ? 'Done' : 'No',
                                    color: AppTheme.tealAccent,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    ref.read(postnatalTabIndexProvider.notifier).state = 1; // TrackingScreen is index 1
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppTheme.accent),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Update Today\'s Log'),
                                ),
                              ),
                            ] else ...[
                              Text(
                                'You haven\'t logged your physical and mental markers yet today.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    ref.read(postnatalTabIndexProvider.notifier).state = 1;
                                  },
                                  child: const Text('Complete Quick Log'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, stack) => Text('Error loading status: $err'),
                ),
                const SizedBox(height: 20),

                // Reminders Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upcoming Reminders',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Offline notifications active on your device:',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        const _ReminderTile(
                          time: '10:00 AM',
                          title: 'Pelvic Floor Exercises',
                          icon: Icons.fitness_center,
                        ),
                        const Divider(height: 24),
                        const _ReminderTile(
                          time: '02:00 PM',
                          title: 'Hydration (Drink Water)',
                          icon: Icons.local_drink,
                        ),
                        const Divider(height: 24),
                        const _ReminderTile(
                          time: '08:00 PM',
                          title: 'Sleep Shift Coordinator',
                          icon: Icons.nightlight,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Immediate Support Button
                ElevatedButton(
                  onPressed: () => _showImmediateSupport(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shield_outlined, size: 24),
                      SizedBox(width: 12),
                      Text(
                        'Immediate Support',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatusIcon({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkSlate,
          ),
        ),
      ],
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final String time;
  final String title;
  final IconData icon;

  const _ReminderTile({
    required this.time,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accent, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppTheme.darkSlate,
                ),
              ),
              const Text(
                'Daily offline reminder',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.accent,
          ),
        ),
      ],
    );
  }
}

class ImmediateSupportBottomSheet extends ConsumerWidget {
  const ImmediateSupportBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 12, bottom: 40),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.shield_outlined, color: Colors.red[400], size: 32),
                const SizedBox(width: 12),
                Text(
                  'Immediate Support',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.darkSlate,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'If you are feeling overwhelmed, distressed, or having thoughts of self-harm, please know that you are not alone. Reach out below or try the quick breathing exercise.',
              style: TextStyle(fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 24),
            
            // Crisis Call Links
            const Text(
              'CRISIS SERVICES (FREE & CONFIDENTIAL)',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            _SupportContactCard(
              title: 'US National Maternal Mental Health Hotline',
              number: '1-833-TLC-MAMA (1-833-852-6262)',
              actionText: 'Call or Text',
              color: AppTheme.accent,
            ),
            const SizedBox(height: 12),
            _SupportContactCard(
              title: 'Suicide & Crisis Lifeline',
              number: '988',
              actionText: 'Call or Text',
              color: Colors.red[400]!,
            ),
            const SizedBox(height: 12),
            _SupportContactCard(
              title: 'Crisis Text Line',
              number: 'Text HOME to 741741',
              actionText: 'Text HOME',
              color: Colors.blueAccent,
            ),
            
            const SizedBox(height: 28),
            
            // Fast Grounding
            const Text(
              'QUICK GROUNDING TECHNIQUE',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Card(
              color: AppTheme.accentLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '4-7-8 Breathing Grounder',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkSlate),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Inhale slowly for 4 seconds.\n• Hold your breath for 7 seconds.\n• Exhale with a "whoosh" for 8 seconds.\n• Repeat this cycle 4 times to calm your nervous system.',
                      style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.darkSlate),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ref.read(postnatalTabIndexProvider.notifier).state = 3; // Resources is index 3
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      child: const Text('Open Interactive Guide'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Dismiss', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportContactCard extends StatelessWidget {
  final String title;
  final String number;
  final String actionText;
  final Color color;

  const _SupportContactCard({
    required this.title,
    required this.number,
    required this.actionText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkSlate),
            ),
            const SizedBox(height: 4),
            Text(
              number,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                const Text(
                  'Saved locally on-device',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
