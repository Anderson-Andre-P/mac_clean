import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/disk_scanner.dart';
import 'package:mac_clean/features/space_map/data/repositories/space_repository_impl.dart';
import 'package:mac_clean/features/space_map/domain/entities/space_entry.dart';

void main() {
  late Directory root;
  late String home;
  late SpaceRepositoryImpl repository;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mac_clean_map');
    home = '${await root.resolveSymbolicLinks()}/home';
    await File('$home/a/b.bin').create(recursive: true);
    await File('$home/a/b.bin').writeAsBytes(List.filled(50, 0));
    await File('$home/c.txt').writeAsString('123');
    await Link('$home/link').create(root.path);
    repository = SpaceRepositoryImpl(const DiskScanner(), root: home);
  });

  tearDown(() => root.delete(recursive: true));

  test('lists folders and files, never links', () async {
    expect(
      await repository.list(home),
      unorderedEquals([
        SpaceEntry(path: '$home/a', isFolder: true),
        SpaceEntry(path: '$home/c.txt', isFolder: false),
      ]),
    );
  });

  test('refuses folders outside the home', () async {
    for (final folder in [root.path, '$home/..', '$home/link', '$home/gone']) {
      await expectLater(
        repository.list(folder),
        throwsA(isA<StorageException>()),
        reason: folder,
      );
    }
  });

  test('measures a folder', () async {
    final entry = await repository.measure(
      SpaceEntry(path: '$home/a', isFolder: true),
      () => false,
    );
    expect(entry.sizeBytes, 50);
    expect(entry.partial, isFalse);
  });
}
