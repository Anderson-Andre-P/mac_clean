import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/disk_scanner.dart';
import 'package:mac_clean/core/system/disk_usage_probe.dart';
import 'package:mac_clean/core/system/git_probe.dart';
import 'package:mac_clean/core/system/safe_trash.dart';
import 'package:mac_clean/core/system/simulator_tool.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';
import 'package:mac_clean/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_kind.dart';
import 'package:mac_clean/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockSimulatorTool extends Mock implements SimulatorTool {}

class MockSystemGateway extends Mock implements SystemGateway {}

void main() {
  late Directory root;
  late String home;
  late MockSystemGateway system;
  late MockSimulatorTool simulators;
  late List<String> trashed;
  late List<String> protected;
  var idleDays = 30;
  const big = 2000;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mac_clean_inv');
    home = '${await root.resolveSymbolicLinks()}/home';
    await Directory('$home/Projects').create(recursive: true);
    trashed = [];
    idleDays = 30;
    protected = [];
    system = MockSystemGateway();
    simulators = MockSimulatorTool();
    // Records instead of removing (RNF21).
    when(() => system.moveToTrash(any())).thenAnswer((call) async {
      trashed.add(call.positionalArguments.single as String);
    });
    when(() => system.isProcessRunning(any())).thenAnswer((_) async => false);
  });

  tearDown(() => root.delete(recursive: true));

  Future<void> write(String path, [int bytes = 10, int fill = 0]) async {
    await File(path).create(recursive: true);
    final raf = await File(path).open(mode: FileMode.write);
    if (fill != 0) await raf.writeByte(fill);
    await raf.truncate(bytes);
    await raf.close();
  }

  Future<void> git(String folder, List<String> args) async {
    final r = await Process.run('/usr/bin/git', ['-C', folder, ...args]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
  }

  InventoryRepository repository({DateTime? now}) {
    final guard = PathGuard(home: home, protectedPaths: protected);
    const scanner = DiskScanner();
    return InventoryRepositoryImpl(
      guard: guard,
      scanner: scanner,
      trash: SafeTrash(guard: guard, scanner: scanner, system: system),
      git: const GitProbe(),
      simulatorTool: simulators,
      usage: const DiskUsageProbe(),
      idleDays: () => idleDays,
      largeFileBytes: () => big,
      oldDownloadDays: () => 90,
      projectFolders: () => ['$home/Projects'],
      now: () => now ?? DateTime.now(),
    );
  }

  Future<Map<String, InventoryItem>> search(
    InventoryKind kind, {
    DateTime? now,
  }) async => {
    for (final item in await repository(
      now: now,
    ).search(kind, SearchCancellation()))
      // The data of an emulator shares paths with its other rows.
      if (item.type == InventoryType.emulatorData)
        'data': item
      else
        item.path.substring(home.length + 1): item,
  };

  InventoryItem item(
    String path,
    InventoryType type, {
    RiskLevel risk = RiskLevel.amber,
    String group = 'g',
    List<String> more = const [],
    List<String> twins = const [],
  }) => InventoryItem(
    paths: [path, ...more],
    type: type,
    group: group,
    sizeBytes: 1,
    risk: risk,
    twins: twins,
  );

  Future<SkipReason?> remove(InventoryItem item) => repository().remove(item);

  group('simulators', () {
    const id = '1919C860-E282-4F8F-9ABB-DC2695A075B6';
    const devices = 'Library/Developer/CoreSimulator/Devices';

    Simulator simulator() => Simulator(
      id: id,
      name: 'iPhone 17',
      runtime: 'iOS 26.5',
      path: '$home/$devices/$id',
      isShutdown: true,
    );

    setUp(
      () =>
          when(() => simulators.list()).thenAnswer((_) async => [simulator()]),
    );

    test('lists each one, to be reviewed', () async {
      await write('$home/$devices/$id/data/x', 100000, 1);
      final found = (await search(InventoryKind.simulators)).values.single;
      expect(found.name, 'iPhone 17 · iOS 26.5');
      expect(found.risk, RiskLevel.amber);
      expect(found.isPermanent, isTrue);
    });

    test('leaves out protected ones', () async {
      protected.add('$home/$devices');
      expect(await search(InventoryKind.simulators), isEmpty);
    });

    test('only the tool deletes, by id', () async {
      when(() => simulators.delete(any()))
          .thenAnswer((_) async => SkipReason.appOpen);
      expect(
        await remove(item('$home/$devices/$id', InventoryType.simulator)),
        SkipReason.appOpen,
      );
      verify(() => simulators.delete(id)).called(1);
      expect(trashed, isEmpty);
    });

    test('nothing else ever reaches the tool', () async {
      for (final type in InventoryType.values) {
        if (type == InventoryType.simulator) continue;
        await remove(item('$home/$devices/$id', type));
      }
      verifyNever(() => simulators.delete(any()));
    });
  });

  group('projects', () {
    final app = 'Projects/app';

    test('finds generated folders only beside their marker', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/out');
      await write('$home/$app/lib/build/code.dart');
      await write('$home/$app/android/build.gradle');
      await write('$home/$app/android/build/out');
      await write('$home/Projects/loose/build/out');
      await write('$home/Projects/web/package.json');
      await write('$home/Projects/web/node_modules/x/yarn.lock');
      await write('$home/Projects/web/node_modules/x/build/pubspec.yaml');
      final found = await search(InventoryKind.projects);
      expect(
        found.keys,
        unorderedEquals([
          '$app/build',
          '$app/android/build',
          'Projects/web/node_modules',
        ]),
      );
      expect(
        found['Projects/web/node_modules']!.type,
        InventoryType.dependencies,
      );
    });

    test('is amber while active and green when idle', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/out');
      final active = await search(InventoryKind.projects);
      expect(active['$app/build']!.risk, RiskLevel.amber);
      final idle = await search(
        InventoryKind.projects,
        now: DateTime.now().add(const Duration(days: 40)),
      );
      expect(idle['$app/build']!.risk, RiskLevel.green);
    });

    test('the idle limit is the chosen one', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/out');
      idleDays = 60;
      final found = await search(
        InventoryKind.projects,
        now: DateTime.now().add(const Duration(days: 40)),
      );
      expect(found['$app/build']!.risk, RiskLevel.amber);
    });

    test('a build folder with source control or keys is red', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/packages/x/.git/HEAD');
      await write('$home/Projects/b/pubspec.yaml');
      await write('$home/Projects/b/build/release.jks');
      final found = await search(InventoryKind.projects);
      expect(found.values.map((i) => i.risk).toSet(), {RiskLevel.red});
    });

    test('a committed build folder is red and cannot be moved', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/code');
      await git('$home/$app', ['init', '-q']);
      await git('$home/$app', ['add', '.']);
      final found = await search(InventoryKind.projects);
      expect(found['$app/build']!.risk, RiskLevel.red);
      expect(
        await remove(item('$home/$app/build', InventoryType.build)),
        SkipReason.blocked,
      );
      expect(trashed, isEmpty);
    });

    test('skips a protected project', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/out');
      protected.add('$home/$app');
      expect(await search(InventoryKind.projects), isEmpty);
    });

    test('does not list a protected build folder', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/out');
      protected.add('$home/$app/build');
      expect(await search(InventoryKind.projects), isEmpty);
    });

    test('moves a build, lock files of packages included', () async {
      await write('$home/Projects/web/package.json');
      await write('$home/Projects/web/node_modules/x/yarn.lock');
      final path = '$home/Projects/web/node_modules';
      expect(await remove(item(path, InventoryType.dependencies)), isNull);
      expect(trashed, [path]);
    });

    test('refuses when the marker is gone or the name is another', () async {
      await write('$home/$app/build/out');
      await write('$home/$app/lib/code');
      for (final name in ['build', 'lib']) {
        expect(
          await remove(item('$home/$app/$name', InventoryType.build)),
          SkipReason.blocked,
        );
      }
      await write('$home/$app/pubspec.yaml');
      expect(
        await remove(item('$home/$app/lib', InventoryType.build)),
        SkipReason.blocked,
      );
      expect(trashed, isEmpty);
    });

    test('refuses a build that gained a key after the search', () async {
      await write('$home/$app/pubspec.yaml');
      await write('$home/$app/build/key.properties');
      expect(
        await remove(item('$home/$app/build', InventoryType.build)),
        SkipReason.blocked,
      );
    });
  });

  group('files', () {
    test('packages come from loose folders and projects', () async {
      await write('$home/Downloads/a.apk');
      await write('$home/Desktop/b.AAB');
      await write('$home/Downloads/c.zip');
      await write('$home/Projects/app/build/app/outputs/d.apk');
      expect(
        (await search(InventoryKind.packages)).keys,
        unorderedEquals([
          'Downloads/a.apk',
          'Desktop/b.AAB',
          'Projects/app/build/app/outputs/d.apk',
        ]),
      );
    });

    test('installers stay out of repositories and links', () async {
      await write('$home/Downloads/a.dmg');
      await write('$home/Documents/repo/.git/HEAD');
      await write('$home/Documents/repo/tools/b.pkg');
      await write('$home/Movies/c.iso');
      await Link('$home/Downloads/link').create('$home/Movies');
      expect((await search(InventoryKind.installers)).keys, [
        'Downloads/a.dmg',
      ]);
    });

    test('old downloads are only those past the limit', () async {
      await write('$home/Downloads/a.pdf');
      await write('$home/Downloads/.hidden');
      await write('$home/Documents/b.pdf');
      expect(await search(InventoryKind.oldDownloads), isEmpty);
      final old = await search(
        InventoryKind.oldDownloads,
        now: DateTime.now().add(const Duration(days: 100)),
      );
      expect(old.keys, ['Downloads/a.pdf']);
      expect(old.values.single.risk, RiskLevel.amber);
    });

    test('a download is only moved from Downloads', () async {
      await write('$home/Documents/b.pdf');
      await write('$home/Downloads/a.pdf');
      expect(
        await remove(item('$home/Documents/b.pdf', InventoryType.download)),
        SkipReason.blocked,
      );
      expect(
        await remove(item('$home/Downloads/a.pdf', InventoryType.download)),
        isNull,
      );
      expect(trashed, ['$home/Downloads/a.pdf']);
    });

    test('large files leave out the Library, bundles and protected', () async {
      for (final path in [
        'Movies/film.mov',
        'Library/x/cache.bin',
        'Pictures/Photos.photoslibrary/db',
        'Keep/secret.bin',
        '.hidden/x.bin',
      ]) {
        await write('$home/$path', big);
      }
      await write('$home/Movies/small.mov', big - 1);
      protected.add('$home/Keep');
      expect((await search(InventoryKind.largeFiles)).keys, [
        'Movies/film.mov',
      ]);
    });

    test('moves the file itself, never a folder or another type', () async {
      await write('$home/Downloads/a.dmg');
      await write('$home/Downloads/folder.dmg/x');
      await write('$home/Documents/thesis.doc');
      expect(
        await remove(item('$home/Downloads/a.dmg', InventoryType.installer)),
        isNull,
      );
      for (final path in ['Downloads/folder.dmg', 'Documents/thesis.doc']) {
        expect(
          await remove(item('$home/$path', InventoryType.installer)),
          SkipReason.blocked,
          reason: path,
        );
      }
      expect(
        await remove(item('$home/Downloads/folder.dmg', InventoryType.file)),
        SkipReason.blocked,
      );
      expect(trashed, ['$home/Downloads/a.dmg']);
    });

    test('refuses files committed to a repository', () async {
      await write('$home/Projects/app/a.apk');
      await git('$home/Projects/app', ['init', '-q']);
      await git('$home/Projects/app', ['add', '.']);
      for (final type in [InventoryType.package, InventoryType.file]) {
        expect(
          await remove(item('$home/Projects/app/a.apk', type)),
          SkipReason.blocked,
        );
      }
      expect(trashed, isEmpty);
    });

    test('refuses red items', () async {
      await write('$home/Downloads/a.dmg');
      expect(
        await remove(
          item(
            '$home/Downloads/a.dmg',
            InventoryType.installer,
            risk: RiskLevel.red,
          ),
        ),
        SkipReason.blocked,
      );
      expect(trashed, isEmpty);
    });
  });

  group('duplicates', () {
    const size = 10 * 1000 * 1000;

    test('groups identical content, not just the same size', () async {
      await write('$home/Documents/a.bin', size);
      await write('$home/Downloads/b.bin', size);
      await write('$home/Downloads/other.bin', size, 7);
      final found = await search(InventoryKind.duplicates);
      expect(
        found.keys,
        unorderedEquals(['Documents/a.bin', 'Downloads/b.bin']),
      );
      expect(found['Documents/a.bin']!.twins, ['$home/Downloads/b.bin']);
    });

    test('never moves the last copy', () async {
      await write('$home/Documents/a.bin', size);
      await write('$home/Downloads/b.bin', size, 7);
      final a = '$home/Documents/a.bin';
      for (final twins in [
        <String>[],
        [a],
        ['$home/Downloads/gone.bin'],
        ['$home/Downloads/b.bin'],
      ]) {
        expect(
          await remove(item(a, InventoryType.duplicate, twins: twins)),
          SkipReason.blocked,
          reason: '$twins',
        );
      }
      await Link('$home/Downloads/link.bin').create(a);
      expect(
        await remove(
          item(a, InventoryType.duplicate, twins: ['$home/Downloads/link.bin']),
        ),
        SkipReason.blocked,
      );
      expect(trashed, isEmpty);
    });

    test('moves a copy while another remains', () async {
      await write('$home/Documents/a.bin', size);
      await write('$home/Downloads/b.bin', size);
      final b = '$home/Downloads/b.bin';
      expect(
        await remove(
          item(b, InventoryType.duplicate, twins: ['$home/Documents/a.bin']),
        ),
        isNull,
      );
      expect(trashed, [b]);
    });
  });

  group('emulators', () {
    final avd = '.android/avd/Pixel.avd';

    setUp(() async {
      await write('$home/$avd/userdata.img', 100);
      await write('$home/$avd/cache.img', 20);
      await write('$home/.android/avd/Pixel.ini');
    });

    test('lists the emulator and, apart, its cache', () async {
      final found = await search(InventoryKind.emulators);
      expect(found[avd]!.paths, ['$home/$avd', '$home/.android/avd/Pixel.ini']);
      expect(found['$avd/cache.img']!.type, InventoryType.emulatorCache);
      expect(found['$avd/cache.img']!.risk, RiskLevel.green);
      expect(
        found.values.map((i) => i.type),
        unorderedEquals([
          InventoryType.emulator,
          InventoryType.emulatorData,
          InventoryType.emulatorCache,
        ]),
      );
    });

    test('moves the emulator with its registration', () async {
      final found = await search(InventoryKind.emulators);
      expect(await remove(found[avd]!), isNull);
      expect(trashed, found[avd]!.paths);
    });

    group('reset', () {
      InventoryItem reset(String name) =>
          item('/x', InventoryType.emulatorData, group: name);

      test('moves only the data, snapshots first', () async {
        for (final name in [
          'snapshots/default_boot/ram.bin',
          'userdata-qemu.img',
          'userdata-qemu.img.qcow2',
          'encryptionkey.img',
          'encryptionkey.img.qcow2',
          'config.ini',
          'sdcard.img',
        ]) {
          await write('$home/$avd/$name');
        }
        expect(await remove(reset('Pixel')), isNull);
        expect(trashed, [
          for (final name in [
            'snapshots',
            'cache.img',
            'encryptionkey.img.qcow2',
            'encryptionkey.img',
            'userdata-qemu.img.qcow2',
            'userdata-qemu.img',
          ])
            '$home/$avd/$name',
        ]);
      });

      test('an open emulator is not touched', () async {
        when(() => system.isProcessRunning(any()))
            .thenAnswer((_) async => true);
        expect(await remove(reset('Pixel')), SkipReason.appOpen);
        expect(trashed, isEmpty);
      });

      test('stops when a file cannot be moved', () async {
        await write('$home/$avd/userdata-qemu.img');
        when(() => system.moveToTrash(any()))
            .thenThrow(const StorageException('x'));
        expect(await remove(reset('Pixel')), SkipReason.failed);
        verify(() => system.moveToTrash(any())).called(1);
      });

      test('refuses names that leave the folder, and unknown ones', () async {
        await write('$home/.android/avd/sub/Pixel.avd/cache.img');
        for (final name in ['', '../avd/Pixel', 'sub/Pixel', 'Gone']) {
          expect(await remove(reset(name)), SkipReason.blocked, reason: name);
        }
        expect(trashed, isEmpty);
      });

      test('a protected emulator stays', () async {
        protected.add('$home/$avd');
        expect(await remove(reset('Pixel')), SkipReason.blocked);
        expect(trashed, isEmpty);
      });
    });

    test('an open emulator stays', () async {
      when(() => system.isProcessRunning(any())).thenAnswer((_) async => true);
      final found = await search(InventoryKind.emulators);
      expect(await remove(found[avd]!), SkipReason.appOpen);
      expect(trashed, isEmpty);
    });

    test('refuses anything that is not that emulator', () async {
      await write('$home/Documents/thesis/x');
      for (final bad in [
        item(
          '$home/$avd/userdata.img',
          InventoryType.emulatorCache,
          group: 'Pixel',
        ),
        item(
          '$home/$avd',
          InventoryType.emulator,
          group: 'Pixel',
          more: ['$home/Documents/thesis'],
        ),
        item(
          '$home/Documents/thesis',
          InventoryType.emulator,
          group: '../../Documents/thesis',
        ),
      ]) {
        expect(await remove(bad), SkipReason.blocked);
      }
      expect(trashed, isEmpty);
    });
  });

  test('a cancelled search stops early', () async {
    await write('$home/Downloads/a.dmg');
    final cancellation = SearchCancellation()..cancel();
    expect(
      await repository().search(InventoryKind.installers, cancellation),
      isEmpty,
    );
  });
}
