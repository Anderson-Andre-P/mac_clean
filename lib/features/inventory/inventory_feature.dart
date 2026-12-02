import 'package:get_it/get_it.dart';

import '../../core/folders/folders_store.dart';
import '../../core/limits/limits_store.dart';
import 'application/inventory_bloc.dart';
import 'data/repositories/inventory_repository_impl.dart';
import 'domain/entities/inventory_kind.dart';
import 'domain/repositories/inventory_repository.dart';
import 'domain/usecases/remove_inventory_item.dart';
import 'domain/usecases/search_inventory.dart';

/// Registers the inventory feature.
void registerInventoryFeature(GetIt sl) {
  sl
    ..registerLazySingleton<InventoryRepository>(
      () => InventoryRepositoryImpl(
        guard: sl(),
        scanner: sl(),
        trash: sl(),
        git: sl(),
        simulatorTool: sl(),
        usage: sl(),
        projectFolders: () => sl<FoldersStore>().projects,
        idleDays: () => sl<LimitsStore>().idleDays,
        oldDownloadDays: () => sl<LimitsStore>().oldDownloadDays,
        largeFileBytes: () => sl<LimitsStore>().largeMegabytes * 1000 * 1000,
      ),
    )
    ..registerLazySingleton(() => SearchInventory(sl()))
    ..registerLazySingleton(() => RemoveInventoryItem(sl()))
    ..registerFactoryParam<InventoryBloc, InventoryKind, void>(
      (kind, _) => InventoryBloc(search: sl(), remove: sl(), kind: kind),
    );
}
