import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/catalogue/catalogue_page.dart';
import '../features/daily/daily_page.dart';
import '../features/home/home_page.dart';
import '../features/management/manage_page.dart';
import '../features/missions/missions_page.dart';
import '../features/onboarding/welcome_page.dart';
import '../features/play/play_controller.dart';
import '../features/play/play_page.dart';
import '../features/progression/progress_page.dart';
import '../features/settings/settings_page.dart';
import '../features/store/store_page.dart';
import '../features/world_map/world_map_page.dart';
import 'game_controller.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final content = ref.read(contentProvider);

  /// Sends unknown or locked shops back to the map, so a page never has to check.
  String? shopGuard(BuildContext _, GoRouterState s) => ref.read(gameProvider).unlockedStores.contains(s.pathParameters['id']) ? null : '/world';

  Page<void> page(GoRouterState s, Widget child) => CustomTransitionPage(
    key: s.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
  );
  GoRoute route(String path, Widget Function(GoRouterState s) build, {GoRouterRedirect? redirect}) => GoRoute(path: path, redirect: redirect, pageBuilder: (_, s) => page(s, build(s)));
  // Only in-app paths are accepted as a way back.
  String from(GoRouterState s, String or) {
    final f = s.uri.queryParameters['from'];
    return f != null && f.startsWith('/') ? f : or;
  }

  final router = GoRouter(
    initialLocation: ref.read(gameProvider).onboarded ? '/home' : '/welcome',
    errorPageBuilder: (_, s) => page(s, const HomePage()),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => ref.read(gameProvider).onboarded ? '/home' : '/welcome'),
      route('/welcome', (_) => const WelcomePage()),
      route('/home', (_) => const HomePage()),
      route('/world', (_) => const WorldMapPage()),
      route('/missions', (_) => const MissionsPage()),
      route(
        '/store/:id',
        (s) => StorePage(key: ValueKey(s.pathParameters['id']), storeId: s.pathParameters['id']!),
        redirect: shopGuard,
      ),
      route(
        '/store/:id/missions',
        (s) => MissionsPage(key: ValueKey(s.pathParameters['id']), storeId: s.pathParameters['id']),
        redirect: shopGuard,
      ),
      route(
        '/store/:id/manage',
        (s) => ManagePage(storeId: s.pathParameters['id']!, tab: s.uri.queryParameters['tab'] ?? 'stock', from: s.uri.queryParameters['from']),
        redirect: shopGuard,
      ),
      route('/mission/:id', (s) {
        final id = s.pathParameters['id']!;
        final PlayRequest r = (missionId: id, storeId: content.mission(id)!.storeId, activity: null);
        return PlayPage(key: ValueKey(r), request: r);
      }, redirect: (_, s) => content.mission(s.pathParameters['id']!) == null ? '/missions' : null),
      route('/free/:id/:activity', (s) {
        final PlayRequest r = (missionId: null, storeId: s.pathParameters['id']!, activity: s.pathParameters['activity']);
        return PlayPage(key: ValueKey(r), request: r);
      }, redirect: (c, s) => shopGuard(c, s) ?? (content.store(s.pathParameters['id']!).activities.contains(s.pathParameters['activity']) ? null : '/store/${s.pathParameters['id']}')),
      route('/catalogue', (_) => const CataloguePage()),
      route('/progress', (s) => ProgressPage(tab: s.uri.queryParameters['tab'] ?? 'badges')),
      route('/daily', (_) => const DailyPage()),
      route('/summary', (_) => const SummaryPage()),
      route('/settings', (s) => SettingsPage(tab: s.uri.queryParameters['tab'] ?? 'sound', from: from(s, '/home'))),
      route('/help', (s) => HelpPage(from: from(s, '/settings?tab=more'))),
      route('/privacy', (s) => TextPage.privacy(from: from(s, '/settings?tab=more'))),
      route('/about', (s) => TextPage.about(from: from(s, '/settings?tab=more'))),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
