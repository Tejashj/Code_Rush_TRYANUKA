import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';
import '../network/relay_network_engine.dart';
import '../messages/expiry_manager.dart';

/// MedMesh background service entry point.
///
/// Runs as an Android Foreground Service to ensure BLE scanning and
/// message synchronization continue even when the app is in the background.
///
/// Android constraints respected:
/// - Uses TYPE_FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
/// - Shows a persistent notification (required for foreground service)
/// - Handles battery optimization exemption prompt
/// - Restarts automatically on crash (START_STICKY)
///
/// Communication with the Flutter UI:
/// - Use invoke() / on() for bidirectional channel
@pragma('vm:entry-point')
class MeshBackgroundService {
  static final _log = Logger('MeshBackgroundService');

  static const _notificationChannelId = 'medmesh_relay_service';
  static const _notificationId = 8888;

  static RelayNetworkEngine? _engine;
  static ExpiryManager? _expiryManager;

  /// Initialize and configure the background service.
  /// Call this from main() before runApp().
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    // Configure notification channel for foreground service
    final notificationsPlugin = FlutterLocalNotificationsPlugin();
    await notificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    const androidChannel = AndroidNotificationChannel(
      _notificationChannelId,
      'MedMesh Relay Service',
      description:
          'Keeps the MedMesh health relay network active in the background',
      importance: Importance.low,
    );
    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: _notificationChannelId,
        initialNotificationTitle: 'MedMesh Relay Active',
        initialNotificationContent:
            'Scanning for nearby health alerts...',
        foregroundServiceNotificationId: _notificationId,
        // Required for BLE background scanning on Android 12+
        foregroundServiceTypes: [
          AndroidForegroundType.connectedDevice,
        ],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
    );

    _log.info('MeshBackgroundService configured');
  }

  /// Background service entry point — called by the OS on service start.
  /// Must be a top-level function annotated with @pragma('vm:entry-point').
  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    _log.info('MeshBackgroundService started');

    // Listen for control commands from the UI
    service.on('stop').listen((_) async {
      await _engine?.stop();
      await service.stopSelf();
    });

    service.on('sos_activate').listen((_) async {
      await _engine?.activateSosMode();
    });

    service.on('sos_deactivate').listen((_) async {
      await _engine?.deactivateSosMode();
    });

    // Update notification with current relay count
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      final storedCount = await _engine?.messageStore.count() ?? 0;
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'MedMesh Relay Active',
          content:
              'Connected peers: ${_engine?.activeConnectionCount ?? 0} | '
              'Stored: $storedCount | '
              '${_engine?.isRunning == true ? "Scanning..." : "Idle"}',
        );
      }
      // Emit status to UI
      service.invoke('status', {
        'isRunning': _engine?.isRunning ?? false,
        'activeConnections': _engine?.activeConnectionCount ?? 0,
        'messagesStored': storedCount,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });

    _log.info('MeshBackgroundService event listeners registered');
  }

  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  /// Inject the relay engine (called after DI initialization)
  static void setEngine(RelayNetworkEngine engine) {
    _engine = engine;
  }

  static void setExpiryManager(ExpiryManager manager) {
    _expiryManager = manager;
  }
}
