import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/services/database_service.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/services/alert_service.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/providers/providers.dart';
import 'dashboard_screen.dart';
import 'tracking_screen.dart';
import 'analytics_screen.dart';
import 'resources_screen.dart';

/// Legacy export wrapper for backward compatibility
class MainShell extends StatelessWidget {
  final Widget? child;
  const MainShell({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return const PostnatalRecoveryMainScreen();
  }
}

/// Primary Self-Contained Entry Shell for Postnatal Recovery Feature Module.
/// Works cleanly inside the Maternal App without external router context.
class PostnatalRecoveryMainScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const PostnatalRecoveryMainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<PostnatalRecoveryMainScreen> createState() => _PostnatalRecoveryMainScreenState();
}

class _PostnatalRecoveryMainScreenState extends ConsumerState<PostnatalRecoveryMainScreen> {
  DatabaseService? _dbService;
  AlertService? _alertService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(postnatalTabIndexProvider.notifier).state = widget.initialIndex;
    });
    _initServices();
  }

  Future<void> _initServices() async {
    try {
      _dbService = await DatabaseService.init();
      _alertService = AlertService();
      await _alertService!.init();
    } catch (e) {
      debugPrint('Postnatal Recovery service init notice: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onTabTapped(int index) {
    ref.read(postnatalTabIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(postnatalTabIndexProvider);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Postnatal Recovery'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return ProviderScope(
      overrides: [
        if (_dbService != null)
          databaseServiceProvider.overrideWithValue(_dbService!),
        if (_alertService != null)
          alertServiceProvider.overrideWithValue(_alertService!),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Postnatal Recovery & Wellness'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: IndexedStack(
          index: currentIndex,
          children: const [
            DashboardScreen(),
            TrackingScreen(),
            AnalyticsScreen(),
            ResourcesScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.roseAccent,
          unselectedItemColor: AppColors.textSecondary,
          elevation: 8,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Overview',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_note_outlined),
              activeIcon: Icon(Icons.edit_note_rounded),
              label: 'Log Vitals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics_rounded),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.library_books_outlined),
              activeIcon: Icon(Icons.library_books_rounded),
              label: 'Resources',
            ),
          ],
        ),
      ),
    );
  }
}
