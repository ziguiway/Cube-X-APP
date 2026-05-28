import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'design/app_bottom_nav.dart';
import 'features/connection/scan_step_page.dart';
import 'features/home/home_page.dart';
import 'features/remote/remote_page.dart';
import 'features/expression/expression_page.dart';
import 'features/settings/settings_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/connect',
    routes: [
      GoRoute(
        path: '/connect',
        builder: (context, state) => const ScanStepPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: '/remote',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RemotePage(),
            ),
          ),
          GoRoute(
            path: '/expression',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExpressionPage(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsPage(),
            ),
          ),
        ],
      ),
    ],
  );
}

class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: true,
      body: child,
      bottomNavigationBar: AppBottomNav(
        selectedIndex: _calcSelectedIndex(context),
        onSelected: (index) => _onItemTapped(index, context),
      ),
    );
  }

  int _calcSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/remote')) return 1;
    if (location.startsWith('/expression')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0: context.go('/');
      case 1: context.go('/remote');
      case 2: context.go('/expression');
      case 3: context.go('/settings');
    }
  }
}
