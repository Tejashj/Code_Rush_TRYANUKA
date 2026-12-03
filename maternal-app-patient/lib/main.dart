import 'package:chiguru_app_interface/core/providers/app_providers.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';
import 'package:chiguru_app_interface/core/services/demo_cohort_bootstrapper.dart';
import 'package:chiguru_app_interface/core/services/env_config_service.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chiguru_app_interface/features/splash/presentation/screens/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await EnvConfigService.load();
  } catch (e) {
    debugPrint('EnvConfigService load notice: $e');
  }

  await SupabaseService.initializeIfConfigured();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    FirebaseFirestore.instance;
  } catch (e) {
    debugPrint('Firebase/Firestore initialization fallback: $e');
  }
  await FirebaseSyncService.instance.initialize();
  await LocalAuthService.initialize();
  await DemoCohortBootstrapper.syncLiveCohortFromCloud();
  await MedMeshIntegrationService.instance.initialize();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('kn'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const ProviderScope(
        child: ChiguruApp(),
      ),
    ),
  );
}

class ChiguruApp extends StatelessWidget {
  const ChiguruApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp(
        title: 'Chiguru',
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
