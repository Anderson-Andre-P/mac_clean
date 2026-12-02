import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../features/apps/application/apps_bloc.dart';
import '../../features/apps/presentation/pages/apps_page.dart';
import '../../features/cleanup/application/cleanup_bloc.dart';
import '../../features/cleanup/presentation/pages/cleanup_page.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static GoRouter create() => GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          currentIndex: shell.currentIndex,
          onSelected: shell.goBranch,
          child: shell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<CleanupBloc>(param1: CleanupScope.mac)
                        ..add(const CleanupStarted()),
                  child: const CleanupPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.apps,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<AppsBloc>()..add(const AppsStarted()),
                  child: const AppsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dev,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<CleanupBloc>(param1: CleanupScope.dev)
                        ..add(const CleanupStarted()),
                  child: const CleanupPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
