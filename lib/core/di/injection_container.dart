import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/apps/apps_feature.dart';
import '../../features/cleanup/cleanup_feature.dart';
import '../../features/inventory/inventory_feature.dart';
import '../../features/space_map/space_map_feature.dart';
import '../access/disk_access_bloc.dart';
import '../dev_mode/dev_mode_bloc.dart';
import '../finder/finder_bloc.dart';
import '../folders/folders_bloc.dart';
import '../folders/folders_store.dart';
import '../limits/limits_bloc.dart';
import '../limits/limits_store.dart';
import '../l10n/language/language_bloc.dart';
import '../logging/app_logger.dart';
import '../logging/debug_app_logger.dart';
import '../storage/prefs/preferences_storage.dart';
import '../system/disk_scanner.dart';
import '../system/disk_usage_probe.dart';
import '../system/git_probe.dart';
import '../system/safe_trash.dart';
import '../system/simulator_tool.dart';
import '../system/system_gateway.dart';
import '../theme/mode/theme_mode_bloc.dart';
import '../utils/path_guard.dart';

/// The service locator. Only the composition root (this file, `lib/app` and
/// `main.dart`) reads it; widgets get blocs through `BlocProvider`.
final GetIt sl = GetIt.instance;

/// Registers core services, then each feature (`register<Feature>Feature`).
/// The only place in `core/` allowed to import `features/`.
Future<void> setupDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerSingleton<AppLogger>(const DebugAppLogger())
    ..registerSingleton<PreferencesStorage>(SharedPreferencesStorage(prefs))
    ..registerLazySingleton(() => ThemeModeBloc(sl()))
    ..registerLazySingleton(() => LanguageBloc(sl()))
    ..registerLazySingleton(() => DevModeBloc(sl()))
    // Without a trustworthy HOME the guard refuses every path.
    ..registerSingleton(FoldersStore(SharedPreferencesStorage(prefs)))
    ..registerSingleton(
      PathGuard(
        home: Platform.environment['HOME'] ?? '',
        protectedPaths: sl<FoldersStore>().protected,
        ownBundle: PathGuard.bundleOf(Platform.resolvedExecutable),
      ),
    )
    ..registerSingleton(const DiskScanner())
    ..registerSingleton<SystemGateway>(const MethodChannelSystemGateway())
    ..registerSingleton(const GitProbe())
    ..registerSingleton(const DiskUsageProbe())
    ..registerFactory(() => SimulatorTool(sl()))
    ..registerLazySingleton(() => FoldersBloc(sl(), sl()))
    ..registerLazySingleton(() => DiskAccessBloc(sl()))
    ..registerLazySingleton(() => FinderBloc(sl()))
    ..registerSingleton(LimitsStore(SharedPreferencesStorage(prefs)))
    ..registerLazySingleton(() => LimitsBloc(sl()))
    ..registerLazySingleton(
      () => SafeTrash(guard: sl(), scanner: sl(), system: sl()),
    );

  registerCleanupFeature(sl);
  registerAppsFeature(sl);
  registerInventoryFeature(sl);
  registerSpaceMapFeature(sl);
}
