import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/screens/epds_survey_screen.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayLogAsync = ref.watch(todayLogProvider);
    final lastEpdsAsync = ref.watch(lastEPDSAssessmentProvider);
    final liveBiometricAsync = ref.watch(liveBiometricProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Elegant dark app bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Aura Recovery',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              background: Container(
                color: AppTheme.surfaceDeep,
              ),
            ),
          ),
          
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Online sync indicator banner
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isOnline
                        ? AppTheme.sageGreen.withValues(alpha: 0.1)
                        : AppTheme.lavenderMuted.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOnline ? AppTheme.sageGreen : AppTheme.lavenderMuted,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isOnline ? Icons.sync : Icons.sync_disabled,
                        color: isOnline ? AppTheme.sageGreen : AppTheme.textMuted,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isOnline 
                              ? 'Online Mode: Automated Supabase sync active' 
                              : 'Offline Mode: All data stored locally on-device',
                          style: TextStyle(
                            fontSize: 13, 
                            color: isOnline ? AppTheme.textLight : AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Live Wearable Vitals Card
                liveBiometricAsync.when(
                  data: (bio) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Live Wearable Telemetry',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.lavenderPrimary),
                                ),
                                Row(
                                  children: [
                                    Icon(Icons.bluetooth_connected, color: AppTheme.sageGreen, size: 16),
                                    SizedBox(width: 4),
                                    Text('Connected', style: TextStyle(color: AppTheme.sageGreen, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildVitalCol(
                                  icon: Icons.favorite,
                                  label: 'Heart Rate',
                                  value: '${bio.heartRate} bpm',
                                  color: Colors.redAccent,
                                ),
                                _buildVitalCol(
                                  icon: Icons.bloodtype,
                                  label: 'SpO2',
                                  value: '${bio.spo2}%',
                                  color: Colors.blueAccent,
                                ),
                                _buildVitalCol(
                                  icon: Icons.electric_bolt,
                                  label: 'HRV',
                                  value: '${bio.hrv.toStringAsFixed(0)} ms',
                                  color: AppTheme.sageGreen,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(strokeWidth: 2),
                            SizedBox(width: 14),
                            Text('Scanning for BLE wearable...', style: TextStyle(color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),

                // Quick Log Tracker Status Card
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
                                  "Today's Recovery Log",
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: logged
                                        ? AppTheme.sageGreen.withValues(alpha: 0.15)
                                        : Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    logged ? 'Completed' : 'Pending',
                                    style: TextStyle(
                                      color: logged ? AppTheme.sageGreen : Colors.amber,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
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
                                  _buildVitalCol(
                                    icon: Icons.water_drop,
                                    label: 'Water',
                                    value: '${log.hydrationLevel} cups',
                                    color: Colors.lightBlue,
                                  ),
                                  _buildVitalCol(
                                    icon: Icons.airline_seat_flat_outlined,
                                    label: 'Sleep Debt',
                                    value: '${log.sleepDebt.toStringAsFixed(1)}h',
                                    color: log.sleepDebt > 2.0 ? AppTheme.coralAlert : AppTheme.sageGreen,
                                  ),
                                  _buildVitalCol(
                                    icon: Icons.check_circle_outline,
                                    label: 'Kegels',
                                    value: log.pelvicFloorRepsCompleted ? 'Done' : 'No',
                                    color: AppTheme.sageGreen,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => ref.read(auraTabIndexProvider.notifier).state = 1,
                                  child: const Text('Update Today\'s Metrics'),
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Maintain your physical & biological recovery baselines by logging today\'s parameters.',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.4),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => ref.read(auraTabIndexProvider.notifier).state = 1,
                                  child: const Text('Complete Recovery Log'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error: $err'),
                ),
                const SizedBox(height: 20),

                // Clinical Screenings Card
                lastEpdsAsync.when(
                  data: (assessment) {
                    final completed = assessment != null;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mental Health Screening (EPDS)',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            if (completed) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Last Screening Score: ${assessment.totalScore}/30',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textLight),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Completed within clinical guidelines',
                                        style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  Icon(Icons.check_circle, color: AppTheme.sageGreen, size: 28),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProviderScope(
                                          parent: ProviderScope.containerOf(context),
                                          child: const EpdsSurveyScreen(),
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Retake Clinical Assessment'),
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Edinburgh Postnatal Depression Scale (EPDS) is a clinically validated screening tool for postpartum anxiety and depression.',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.4),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProviderScope(
                                          parent: ProviderScope.containerOf(context),
                                          child: const EpdsSurveyScreen(),
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Take Clinical Assessment'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error: $err'),
                ),
                const SizedBox(height: 20),

                // Active Offline Reminders
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Offline Notification Alarms',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        _buildReminderRow('10:00 AM', 'Kegel exercises check'),
                        const Divider(height: 24, color: Color(0xFF28253B)),
                        _buildReminderRow('02:00 PM', 'Hydration reminder'),
                        const Divider(height: 24, color: Color(0xFF28253B)),
                        _buildReminderRow('08:00 PM', 'Shift coordinates for sleep'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalCol({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textLight),
        ),
      ],
    );
  }

  Widget _buildReminderRow(String time, String desc) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.alarm, color: AppTheme.lavenderPrimary, size: 20),
            const SizedBox(width: 12),
            Text(desc, style: const TextStyle(color: AppTheme.textLight, fontSize: 14)),
          ],
        ),
        Text(
          time,
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lavenderPrimary, fontSize: 14),
        )
      ],
    );
  }
}
