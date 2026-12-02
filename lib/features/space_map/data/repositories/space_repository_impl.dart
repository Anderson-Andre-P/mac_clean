import 'dart:io';

import '../../../../core/error/app_exception.dart';
import '../../../../core/system/disk_scanner.dart';
import '../../domain/entities/space_entry.dart';
import '../../domain/repositories/space_repository.dart';

final class SpaceRepositoryImpl implements SpaceRepository {
  const SpaceRepositoryImpl(this._scanner, {required this.root});

  final DiskScanner _scanner;

  @override
  final String root;

  @override
  Future<List<SpaceEntry>> list(String folder) async {
    if (folder != root &&
        (!folder.startsWith('$root/') ||
            folder.split('/').contains('..') ||
            !await _scanner.isUnlinked(folder, root))) {
      throw const StorageException('Outside the home folder');
    }
    try {
      return [
        await for (final e in Directory(folder).list(followLinks: false))
          if (e is! Link) SpaceEntry(path: e.path, isFolder: e is Directory),
      ];
    } on FileSystemException catch (error) {
      throw StorageException('Could not list the folder', cause: error);
    }
  }

  @override
  Future<SpaceEntry> measure(
    SpaceEntry entry,
    bool Function() shouldStop,
  ) async {
    final info = await _scanner.inspect(entry.path, shouldStop: shouldStop);
    return SpaceEntry(
      path: entry.path,
      isFolder: entry.isFolder,
      sizeBytes: info.sizeBytes,
      partial: info.unreadable,
    );
  }
}
