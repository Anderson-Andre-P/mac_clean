import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/apps/apps_feature.dart';
import '../../features/cleanup/cleanup_feature.dart';
import '../dev_mode/dev_mode_bloc.dart';
import '../logging/app_logger.dart';
import '../logging/debug_app_logger.dart';
import '../storage/prefs/preferences_storage.dart';
import '../system/disk_scanner.dart';
import '../system/safe_trash.dart';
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
    ..registerLazySingleton(() => DevModeBloc(sl()))
    // Without a trustworthy HOME the guard refuses every path.
    ..registerSingleton(PathGuard(home: Platform.environment['HOME'] ?? ''))
    ..registerSingleton(const DiskScanner())
    ..registerSingleton<SystemGateway>(const MethodChannelSystemGateway())
    ..registerLazySingleton(
      () => SafeTrash(guard: sl(), scanner: sl(), system: sl()),
    );

  registerCleanupFeature(sl);
  registerAppsFeature(sl);
}
