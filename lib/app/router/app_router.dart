import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/practice/presentation/practice_screen.dart';
import '../../features/words/presentation/words_screen.dart';
import '../../features/words/presentation/word_detail_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/widget/presentation/widget_guide_screen.dart';

import 'app_shell.dart';
import 'startup_gate.dart';
import 'navigation_error_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => StartupGate(child: child),
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) =>
                AppShell(navigationShell: navigationShell),
            branches: [
              _branch('/', const HomeScreen()),
              _branch('/words', const WordsScreen()),
              _branch('/progress', const ProgressScreen()),
              _branch('/settings', const SettingsScreen()),
              _branch('/chat', const ChatScreen()),
            ],
          ),
          GoRoute(
            path: '/practice',
            builder: (context, state) =>
                PracticeScreen(ids: state.uri.queryParameters['ids'] ?? ''),
          ),
          GoRoute(
            path: '/word/:id',
            builder: (context, state) =>
                WordDetailScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/widget-guide',
            builder: (context, state) => const WidgetGuideScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NavigationErrorScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          NoTransitionPage(key: state.pageKey, child: screen),
    ),
  ],
);
