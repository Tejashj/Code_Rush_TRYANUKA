import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/config/env_config.dart';
import 'core/providers/service_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.load();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    // Touch FirebaseFirestore.instance so Firestore is bound to the initialized app.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  } catch (e) {
    debugPrint('Firebase/Firestore initialization fallback: $e');
  }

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
