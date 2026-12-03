import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/services/alert_service.dart';
import 'package:chiguru_app_interface/features/aura/services/ble_wearable_service.dart';
import 'package:chiguru_app_interface/features/aura/services/secure_database_service.dart';
import 'package:chiguru_app_interface/features/aura/services/sync_queue_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'analytics_screen.dart';
import 'dashboard_screen.dart';
import 'epds_survey_screen.dart';
import 'local_crisis_protocol_screen.dart';
import 'resources_screen.dart';
import 'tracking_screen.dart';

/// Backward-compatible alias
class MainShell extends StatelessWidget {
  final Widget? child;
  const MainShell({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return const AuraMainScreen();
  }
}

/// Self-contained entry shell for the Aura Postnatal Mental Health & EPDS
/// module. Initializes its own Isar DB & scoped Riverpod providers so it never
/// crashes with UnimplementedError or missing GoRouter when opened from FeaturesHub.
class AuraMainScreen extends StatefulWidget {
  final int initialIndex;
  final bool openEpdsFirst;

  const AuraMainScreen({
    super.key,
    this.initialIndex = 0,
    this.openEpdsFirst = false,
  });

  @override
  State<AuraMainScreen> createState() => _AuraMainScreenState();
}

class _AuraMainScreenState extends State<AuraMainScreen> {
  SecureDatabaseService? _dbService;
  SyncQueueService? _syncService;
  BleWearableService? _bleService;
  AlertService? _alertService;
  bool _isLoading = true;
  bool _showEpds = false;

  @override
  void initState() {
    super.initState();
    _showEpds = widget.openEpdsFirst;
    _initServices();
  }

  Future<void> _initServices() async {
    try {
      final db = await SecureDatabaseService.init();
      final sync = SyncQueueService(db)..startListening();
      final ble = BleWearableService(db);
      final alert = AlertService();
      await alert.init();
      _dbService = db;
      _syncService = sync;
      _bleService = ble;
      _alertService = alert;
    } catch (e) {
      debugPrint('Aura service init notice: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _bleService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _dbService == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Aura Mental Health'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ProviderScope(
      overrides: [
        databaseServiceProvider.overrideWithValue(_dbService!),
        syncQueueServiceProvider.overrideWithValue(_syncService!),
        bleWearableServiceProvider.overrideWithValue(_bleService!),
        alertServiceProvider.overrideWithValue(_alertService!),
        auraTabIndexProvider.overrideWith((ref) => widget.initialIndex),
      ],
      child: _showEpds
          ? EpdsSurveyScreen(
              onCompleted: () {
                if (mounted) {
                  setState(() => _showEpds = false);
                }
              },
            )
          : const _AuraShellBody(),
    );
  }
}

class _AuraShellBody extends ConsumerWidget {
  const _AuraShellBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEmergencyLocked = ref.watch(epdsLockProvider);
    if (isEmergencyLocked) {
      return const LocalCrisisProtocolScreen();
    }

    final currentIndex = ref.watch(auraTabIndexProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aura Mental Health & EPDS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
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
        onTap: (index) => ref.read(auraTabIndexProvider.notifier).state = index,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note_outlined),
            activeIcon: Icon(Icons.edit_note),
            label: 'Track',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books_outlined),
            activeIcon: Icon(Icons.library_books),
            label: 'Resources',
          ),
        ],
      ),
    );
  }
}
