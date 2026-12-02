import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../core/constants/assets/app_rules.dart';
import 'application/cleanup_bloc.dart';
import 'data/datasources/disk_scanner.dart';
import 'data/datasources/system_gateway.dart';
import 'data/models/clean_rule_model.dart';
import 'data/repositories/cleanup_repository_impl.dart';
import 'domain/repositories/cleanup_repository.dart';
import 'domain/services/path_guard.dart';
import 'domain/usecases/clean_items.dart';
import 'domain/usecases/get_disk_space.dart';
import 'domain/usecases/open_trash.dart';
import 'domain/usecases/scan_disk.dart';

/// Registers the cleanup feature. Without a trustworthy `HOME` the guard
/// refuses every path, so nothing can be listed or removed.
void registerCleanupFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SystemGateway>(
      () => const MethodChannelSystemGateway(),
    )
    ..registerLazySingleton<CleanupRepository>(
      () => CleanupRepositoryImpl(
        loadRules: () async => CleanRuleModel.parseAll(
          await rootBundle.loadString(AppRules.cleanup),
        ),
        guard: PathGuard(home: Platform.environment['HOME'] ?? ''),
        scanner: const DiskScanner(),
        system: sl(),
      ),
    )
    ..registerLazySingleton(() => ScanDisk(sl()))
    ..registerLazySingleton(() => CleanItems(sl()))
    ..registerLazySingleton(() => GetDiskSpace(sl()))
    ..registerLazySingleton(() => OpenTrash(sl()))
    ..registerFactory(
      () => CleanupBloc(
        scanDisk: sl(),
        cleanItems: sl(),
        getDiskSpace: sl(),
        openTrash: sl(),
      ),
    );
}
