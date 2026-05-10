import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/knives/add_knife_screen.dart';
import '../features/knives/knife_detail_screen.dart';
import '../features/knives/knives_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/pairing_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/sharpening/calibration_screen.dart';
import '../features/sharpening/pre_session_screen.dart';
import '../features/sharpening/sharpen_screen.dart';
import '../features/sharpening/summary_screen.dart';
import 'app_shell.dart';

/// Single source of truth for navigation paths. Keeps string literals
/// out of feature code.
class AppRoutes {
  AppRoutes._();

  static const onboarding = '/onboarding';
  static const pairing = '/pairing';

  static const home = '/home';
  static const knives = '/knives';
  static const history = '/history';
  static const settings = '/settings';

  /// Knife profile (read-only). `:id` is the knife id.
  static const knifeDetail = '/knives/:id';

  /// Add or edit a knife — presented as a modal per `design/flow.md`.
  /// Top-level so it can be entered from any tab. Use `?editId=...` to edit.
  static const addKnife = '/add-knife';

  static const sharpeningRoot = '/sharpening/:knifeId';
  static const preSession = '/sharpening/:knifeId/pre-session';
  static const calibration = '/sharpening/:knifeId/calibration';
  static const sharpen = '/sharpening/:knifeId/sharpen';

  /// Post-session summary (also reachable from history).
  static const sessionSummary = '/sessions/:sessionId';

  /// Standalone calibration from Settings → Recalibrate device.
  static const recalibrate = '/recalibrate';
}

final _rootNavKey = GlobalKey<NavigatorState>();
final _homeNavKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _knivesNavKey = GlobalKey<NavigatorState>(debugLabel: 'knives');
final _historyNavKey = GlobalKey<NavigatorState>(debugLabel: 'history');
final _settingsNavKey = GlobalKey<NavigatorState>(debugLabel: 'settings');

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootNavKey,
    initialLocation: AppRoutes.home,
    routes: [
      // Onboarding lives outside the shell — no tab bar.
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.pairing,
        builder: (_, _) => const PairingScreen(),
      ),

      // Add-knife modal (top-level so it can be entered from any tab).
      GoRoute(
        path: AppRoutes.addKnife,
        parentNavigatorKey: _rootNavKey,
        pageBuilder: (context, state) {
          final editId = state.uri.queryParameters['editId'];
          return MaterialPage(
            fullscreenDialog: true,
            child: AddKnifeScreen(editingKnifeId: editId),
          );
        },
      ),

      // Sharpening session flow — pushed over the active tab.
      GoRoute(
        path: AppRoutes.preSession,
        parentNavigatorKey: _rootNavKey,
        builder: (_, state) =>
            PreSessionScreen(knifeId: state.pathParameters['knifeId']!),
      ),
      GoRoute(
        path: AppRoutes.calibration,
        parentNavigatorKey: _rootNavKey,
        builder: (_, state) => CalibrationScreen(
          mode: CalibrationMode.session,
          knifeId: state.pathParameters['knifeId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.sharpen,
        parentNavigatorKey: _rootNavKey,
        builder: (_, state) =>
            SharpenScreen(knifeId: state.pathParameters['knifeId']!),
      ),
      GoRoute(
        path: AppRoutes.sessionSummary,
        parentNavigatorKey: _rootNavKey,
        builder: (_, state) =>
            SummaryScreen(sessionId: state.pathParameters['sessionId']!),
      ),

      // Standalone calibration entry — Settings → Recalibrate device.
      GoRoute(
        path: AppRoutes.recalibrate,
        parentNavigatorKey: _rootNavKey,
        pageBuilder: (_, _) => const MaterialPage(
          fullscreenDialog: true,
          child: CalibrationScreen(mode: CalibrationMode.standalone),
        ),
      ),

      // Four-tab shell — preserves per-branch stack state.
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _knivesNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.knives,
                builder: (_, _) => const KnivesScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => KnifeDetailScreen(
                      knifeId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _historyNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (_, _) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _settingsNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
