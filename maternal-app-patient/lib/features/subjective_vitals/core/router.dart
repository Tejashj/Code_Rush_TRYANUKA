import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/features/daily_checkin_screen.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/vision_bp_estimator.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/shared/widgets/glass_card.dart';

// Placeholder screen for the dashboard
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subjective Vitals Dashboard')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Start Daily Check-In', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DailyCheckinScreen()),
              );
            },
          ),
          const Divider(),
          // --- Preeclampsia Indicators ---
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'PREECLAMPSIA INDICATORS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: Colors.white54,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.visibility, color: Color(0xFF00FFCC)),
            title: const Text('Vision-Based BP Estimation'),
            subtitle: const Text('Assess visual disturbances for blood pressure risk', style: TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VisionBPFullScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Kinesthetic Vitals (Fetal Movement)'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Kinesthetic Vitals')),
              );
            },
          ),
          ListTile(
            title: const Text('Sensory & Neurological Perception'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Sensory Vitals')),
              );
            },
          ),
          ListTile(
            title: const Text('Excretory & Secretory Vitals'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Excretory Vitals')),
              );
            },
          ),
          ListTile(
            title: const Text('Musculoskeletal Pain Profiles'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Pain Profiles')),
              );
            },
          ),
          ListTile(
            title: const Text('The Intuition Index'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Intuition Index')),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Placeholder screens for features
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(child: Text(title)),
    );
  }
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/vision-bp',
      builder: (context, state) => const VisionBPFullScreen(),
    ),
    GoRoute(
      path: '/kinesthetic',
      builder: (context, state) => const PlaceholderScreen(title: 'Kinesthetic Vitals'),
    ),
    GoRoute(
      path: '/sensory',
      builder: (context, state) => const PlaceholderScreen(title: 'Sensory Vitals'),
    ),
    GoRoute(
      path: '/excretory',
      builder: (context, state) => const PlaceholderScreen(title: 'Excretory Vitals'),
    ),
    GoRoute(
      path: '/pain',
      builder: (context, state) => const PlaceholderScreen(title: 'Pain Profiles'),
    ),
    GoRoute(
      path: '/intuition',
      builder: (context, state) => const PlaceholderScreen(title: 'Intuition Index'),
    ),
    GoRoute(
      path: '/checkin',
      builder: (context, state) => const DailyCheckinScreen(),
    ),
  ],
);

/// Full-screen standalone wrapper for the Vision BP Estimator.
class VisionBPFullScreen extends ConsumerStatefulWidget {
  const VisionBPFullScreen({super.key});

  @override
  ConsumerState<VisionBPFullScreen> createState() => _VisionBPFullScreenState();
}

class _VisionBPFullScreenState extends ConsumerState<VisionBPFullScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Vision & Blood Pressure',
            style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1.2)),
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
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: GlassCard(
              child: VisionBPEstimator(
                onVisionUpdated: (blur, scotoma, scotomaCount, photopsia, diplopia, durationMin, risk, systolic, diastolic) {
                  // State can be submitted or tracked here
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
