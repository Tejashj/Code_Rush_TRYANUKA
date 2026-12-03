import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/config/env_config.dart';
import 'core/providers/service_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.load();

  final container = ProviderContainer();
  await Future.wait([
    container.read(supabaseDesktopServiceProvider).initialize(),
    container.read(firebaseDesktopBridgeProvider).startListening(),
    container.read(deviceIdentityServiceProvider).loadOrCreate(),
  ]);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ChiguruDoctorDesktopApp(),
    ),
  );
}
