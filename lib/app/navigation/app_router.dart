import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/keys/storage_keys.dart';
import '../../core/di/injection_container.dart';
import '../../core/storage/prefs/preferences_storage.dart';
import '../../features/apps/application/apps_bloc.dart';
import '../../features/apps/presentation/pages/apps_page.dart';
import '../../features/cleanup/application/cleanup_bloc.dart';
import '../../features/cleanup/application/disk_usage_bloc.dart';
import '../../features/cleanup/presentation/pages/cleanup_page.dart';
import '../../features/home/presentation/home_strings.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/inventory/application/inventory_bloc.dart';
import '../../features/inventory/domain/entities/inventory_kind.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/space_map/application/space_map_bloc.dart';
import '../../features/space_map/presentation/pages/space_map_page.dart';
import '../../features/welcome/presentation/pages/welcome_page.dart';
import 'app_routes.dart';
import 'tabbed_section.dart';

abstract final class AppRouter {
  static const _done = 'done';

  static GoRouter create() => GoRouter(
    initialLocation:
        sl<PreferencesStorage>().getString(StorageKeys.welcomed) == _done
        ? AppRoutes.home
        : AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => WelcomePage(
          onDone: () {
            sl<PreferencesStorage>().setString(StorageKeys.welcomed, _done);
            context.go(AppRoutes.home);
          },
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          currentIndex: shell.currentIndex,
          onSelected: shell.goBranch,
          child: shell,
        ),
        // In the order of HomeShell's sections.
        branches: [
          _branch(_cleanup(AppRoutes.home, CleanupScope.mac)),
          _branch(
            GoRoute(
              path: AppRoutes.apps,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<AppsBloc>()..add(const AppsStarted()),
                child: const AppsPage(),
              ),
            ),
          ),
          _branch(
            _tabs(HomeStrings.fileTabs, [
              _inventory(AppRoutes.largeFiles, InventoryKind.largeFiles),
              _inventory(AppRoutes.duplicates, InventoryKind.duplicates),
              _inventory(AppRoutes.installers, InventoryKind.installers),
              _inventory(AppRoutes.oldDownloads, InventoryKind.oldDownloads),
            ]),
          ),
          _branch(
            GoRoute(
              path: AppRoutes.spaceMap,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<SpaceMapBloc>(),
                child: const SpaceMapPage(),
              ),
            ),
          ),
          _branch(
            _tabs(HomeStrings.devTabs, [
              _cleanup(AppRoutes.devCaches, CleanupScope.dev),
              _inventory(AppRoutes.devProjects, InventoryKind.projects),
              _inventory(AppRoutes.devPackages, InventoryKind.packages),
              _inventory(AppRoutes.devEmulators, InventoryKind.emulators),
              _inventory(AppRoutes.devSimulators, InventoryKind.simulators),
            ]),
          ),
          _branch(
            GoRoute(
              path: AppRoutes.settings,
              builder: (context, state) => const SettingsPage(),
            ),
          ),
        ],
      ),
    ],
  );

  static StatefulShellBranch _branch(RouteBase route) =>
      StatefulShellBranch(routes: [route]);

  static RouteBase _tabs(List<String> labels, List<RouteBase> pages) =>
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabbedSection(
          labels: labels,
          selected: shell.currentIndex,
          onSelected: shell.goBranch,
          child: shell,
        ),
        branches: [for (final page in pages) _branch(page)],
      );

  static GoRoute _cleanup(String path, CleanupScope scope) => GoRoute(
    path: path,
    builder: (context, state) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<DiskUsageBloc>()),
        BlocProvider(
          create: (_) =>
              sl<CleanupBloc>(param1: scope)..add(const CleanupStarted()),
        ),
      ],
      child: const CleanupPage(),
    ),
  );

  static GoRoute _inventory(String path, InventoryKind kind) => GoRoute(
    path: path,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<InventoryBloc>(param1: kind),
      child: const InventoryPage(),
    ),
  );
}
