import 'package:get_it/get_it.dart';

import 'application/apps_bloc.dart';
import 'data/repositories/apps_repository_impl.dart';
import 'domain/repositories/apps_repository.dart';
import 'domain/usecases/inspect_app.dart';
import 'domain/usecases/list_apps.dart';
import 'domain/usecases/remove_app_files.dart';

/// Registers the apps feature.
void registerAppsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<AppsRepository>(
      () => AppsRepositoryImpl(
        guard: sl(),
        scanner: sl(),
        system: sl(),
        trash: sl(),
      ),
    )
    ..registerLazySingleton(() => ListApps(sl()))
    ..registerLazySingleton(() => InspectApp(sl()))
    ..registerLazySingleton(() => RemoveAppFiles(sl()))
    ..registerFactory(
      () => AppsBloc(listApps: sl(), inspectApp: sl(), removeFiles: sl()),
    );
}
