import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:chiguru_app_interface/features/aura/screens/main_shell.dart';
import 'package:chiguru_app_interface/features/aura/screens/dashboard_screen.dart';
import 'package:chiguru_app_interface/features/aura/screens/tracking_screen.dart';
import 'package:chiguru_app_interface/features/aura/screens/analytics_screen.dart';
import 'package:chiguru_app_interface/features/aura/screens/resources_screen.dart';
import 'package:chiguru_app_interface/features/aura/screens/epds_survey_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/tracking',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TrackingScreen(),
            ),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalyticsScreen(),
            ),
          ),
          GoRoute(
            path: '/resources',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ResourcesScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/epds-survey',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EpdsSurveyScreen(),
      ),
    ],
  );
});
