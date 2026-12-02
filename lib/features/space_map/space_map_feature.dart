import 'package:get_it/get_it.dart';

import '../../core/utils/path_guard.dart';
import 'application/space_map_bloc.dart';
import 'data/repositories/space_repository_impl.dart';
import 'domain/repositories/space_repository.dart';
import 'domain/usecases/list_space.dart';
import 'domain/usecases/measure_space.dart';

/// Registers the space map feature.
void registerSpaceMapFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SpaceRepository>(
      () => SpaceRepositoryImpl(sl(), root: sl<PathGuard>().home),
    )
    ..registerLazySingleton(() => ListSpace(sl()))
    ..registerLazySingleton(() => MeasureSpace(sl()))
    ..registerFactory(() => SpaceMapBloc(list: sl(), measure: sl()));
}
