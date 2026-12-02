import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../core/constants/assets/app_rules.dart';
import '../../core/utils/path_guard.dart';
import 'application/cleanup_bloc.dart';
import 'application/disk_usage_bloc.dart';
import 'data/models/clean_rule_model.dart';
import 'data/repositories/cleanup_repository_impl.dart';
import 'data/repositories/disk_usage_repository_impl.dart';
import 'data/repositories/scan_preferences_impl.dart';
import 'domain/repositories/cleanup_repository.dart';
import 'domain/repositories/disk_usage_repository.dart';
import 'domain/usecases/measure_disk_part.dart';
import 'domain/repositories/scan_preferences.dart';
import 'domain/usecases/clean_items.dart';
import 'domain/usecases/get_disabled_categories.dart';
import 'domain/usecases/set_disabled_categories.dart';
import 'domain/usecases/get_disk_space.dart';
import 'domain/usecases/open_trash.dart';
import 'domain/usecases/scan_disk.dart';

/// Registers the cleanup feature.
void registerCleanupFeature(GetIt sl) {
  sl
    ..registerLazySingleton<CleanupRepository>(
      () => CleanupRepositoryImpl(
        loadRules: () async => CleanRuleModel.parseAll(
          await rootBundle.loadString(AppRules.cleanup),
        ),
        guard: sl(),
        scanner: sl(),
        system: sl(),
        trash: sl(),
      ),
    )
    ..registerLazySingleton<DiskUsageRepository>(
      () => DiskUsageRepositoryImpl(sl(), home: sl<PathGuard>().home),
    )
    ..registerLazySingleton(() => MeasureDiskPart(sl()))
    ..registerLazySingleton(
      // Measures once, when the first screen needs it.
      () => DiskUsageBloc(sl())..add(const DiskUsageRequested()),
    )
    ..registerLazySingleton<ScanPreferences>(() => ScanPreferencesImpl(sl()))
    ..registerLazySingleton(() => GetDisabledCategories(sl()))
    ..registerLazySingleton(() => SetDisabledCategories(sl()))
    ..registerLazySingleton(() => ScanDisk(sl()))
    ..registerLazySingleton(() => CleanItems(sl()))
    ..registerLazySingleton(() => GetDiskSpace(sl()))
    ..registerLazySingleton(() => OpenTrash(sl()))
    ..registerFactoryParam<CleanupBloc, CleanupScope, void>(
      (scope, _) => CleanupBloc(
        scope: scope,
        scanDisk: sl(),
        cleanItems: sl(),
        getDiskSpace: sl(),
        openTrash: sl(),
        getDisabled: sl(),
        setDisabled: sl(),
      ),
    );
}
