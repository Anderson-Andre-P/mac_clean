import 'dart:io';

import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/disk_scanner.dart';
import 'package:mac_clean/core/system/safe_trash.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mac_clean/features/cleanup/data/repositories/cleanup_repository_impl.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_category.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_item.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_report.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_rule.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/cleanup/domain/repositories/cleanup_repository.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records instead of removing: tests never touch the real Trash (RNF21).
class _FakeSystem implements SystemGateway {
  final trashed = <String>[];
  final failing = <String>{};
  final running = <String>{};

  @override
  Future<void> moveToTrash(String path) async {
    if (failing.contains(path)) throw const StorageException('busy');
    trashed.add(path);
  }

  @override
  Future<bool> isAnyRunning(List<String> bundleIds) async =>
      bundleIds.any(running.contains);

  @override
  Future<bool> isProcessRunning(List<String> names) async =>
      names.any(running.contains);

  @override
  Future<void> revealInFinder(String path) async {}

  @override
  Future<void> quickLook(String path) async {}

  @override
  Future<String?> pickFolder() async => null;

  @override
  Future<bool> hasFullDiskAccess() async => false;

  @override
  Future<void> openPrivacySettings() async {}

  @override
  Future<DiskCapacity> diskSpace() async => (total: 100, free: 40);

  @override
  Future<List<NativeApp>> installedApps() async => const [];

  @override
  Future<void> openTrash() async {}
}

CleanRule _rule({
  RiskLevel risk = RiskLevel.green,
  List<String> paths = const ['~/Library/Caches/*'],
  List<String> excludes = const [],
  List<String> closeApps = const [],
  List<String> closeProcesses = const [],
}) => CleanRule(
  id: 'rule',
  category: CleanCategory.appCaches,
  risk: risk,
  reasons: const {'pt': 'motivo'},
  paths: paths,
  excludes: excludes,
  closeApps: closeApps,
  closeProcesses: closeProcesses,
);

void main() {
  late Directory root;
  late String home;
  late _FakeSystem system;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mac_clean_test');
    home = '${await root.resolveSymbolicLinks()}/home';
    await Directory('$home/Library/Caches').create(recursive: true);
    system = _FakeSystem();
  });

  tearDown(() => root.delete(recursive: true));

  String cache(String name) => '$home/Library/Caches/$name';

  Future<void> write(String path, [int bytes = 10]) async {
    await File(path).create(recursive: true);
    await File(path).writeAsBytes(List.filled(bytes, 0));
  }

  CleanupRepository repository(
    List<CleanRule> rules, {
    List<String> protectedPaths = const [],
  }) {
    final guard = PathGuard(home: home, protectedPaths: protectedPaths);
    const scanner = DiskScanner();
    return CleanupRepositoryImpl(
      loadRules: () async => rules,
      guard: guard,
      scanner: scanner,
      system: system,
      trash: SafeTrash(guard: guard, scanner: scanner, system: system),
    );
  }

  Future<List<String>> scanNames(CleanupRepository repo) async {
    final result = await repo.scan(
      categories: {CleanCategory.appCaches},
      cancellation: ScanCancellation(),
    );
    return [for (final item in result.items) item.name];
  }

  CleanItem itemAt(String path, [CleanRule? rule]) =>
      CleanItem(path: path, sizeBytes: 10, rule: rule ?? _rule());

  group('scan', () {
    test('lists matches with their recursive size', () async {
      await write('${cache('a')}/x/one', 30);
      await write('${cache('a')}/two', 12);
      final result = await repository([_rule()]).scan(
        categories: {CleanCategory.appCaches},
        cancellation: ScanCancellation(),
      );
      expect(result.items.single.path, cache('a'));
      expect(result.items.single.sizeBytes, 42);
    });

    test('skips excluded, empty and protected entries', () async {
      await write('${cache('com.apple.x')}/f');
      await write('${cache('mine')}/f');
      await write('${cache('ok')}/f');
      await Directory(cache('empty')).create();
      final repo = repository(
        [
          _rule(excludes: ['com.apple.*']),
        ],
        protectedPaths: [cache('mine')],
      );
      expect(await scanNames(repo), ['ok']);
    });

    test('skips a folder holding source control or keys', () async {
      await write('${cache('repo')}/sub/.git/config');
      await write('${cache('keys')}/sub/release.jks');
      expect(await scanNames(repository([_rule()])), isEmpty);
    });

    test('neither lists nor measures through symbolic links', () async {
      await write('$home/Documents/secret', 500);
      await Link(cache('link')).create('$home/Documents');
      await write('${cache('a')}/f', 10);
      await Link('${cache('a')}/inner').create('$home/Documents');
      final result = await repository([_rule()]).scan(
        categories: {CleanCategory.appCaches},
        cancellation: ScanCancellation(),
      );
      expect(result.items.single.name, 'a');
      expect(result.items.single.sizeBytes, 10);
      expect(result.unreadable, isEmpty);
    });

    test('ignores red rules and other categories', () async {
      await write('${cache('a')}/f');
      expect(
        await scanNames(repository([_rule(risk: RiskLevel.red)])),
        isEmpty,
      );
      final other = await repository([_rule()]).scan(
        categories: {CleanCategory.logs},
        cancellation: ScanCancellation(),
      );
      expect(other.items, isEmpty);
    });

    test('lists a path once when two rules match it', () async {
      await write('${cache('a')}/f');
      expect(await scanNames(repository([_rule(), _rule()])), ['a']);
    });

    test('stops when cancelled', () async {
      await write('${cache('a')}/f');
      await write('${cache('b')}/f');
      final cancellation = ScanCancellation();
      final result = await repository([_rule()]).scan(
        categories: {CleanCategory.appCaches},
        cancellation: cancellation,
        onItem: (_) => cancellation.cancel(),
      );
      expect(result.cancelled, isTrue);
      expect(result.items, hasLength(1));
    });

    test('expands a wildcard in the middle of the path', () async {
      await write('$home/Library/App/P1/Code Cache/f');
      await write('$home/Library/App/P1/Cookies');
      final repo = repository([
        _rule(paths: ['~/Library/App/*/Code Cache']),
      ]);
      expect(await scanNames(repo), ['Code Cache']);
    });
  });

  group('moveToTrash', () {
    test('a failing item does not stop the batch', () async {
      await write('${cache('a')}/f');
      await write('${cache('b')}/f');
      system.failing.add(cache('a'));
      final report = await repository([])
          .moveToTrash([itemAt(cache('a')), itemAt(cache('b'))]);
      expect(report.moved.single.path, cache('b'));
      expect(report.movedBytes, 10);
      expect(report.skipped.single.reason, SkipReason.failed);
    });

    test('refuses an item swapped for a link after the scan', () async {
      await write('$home/Documents/secret');
      await Link(cache('a')).create('$home/Documents');
      final report = await repository([]).moveToTrash([itemAt(cache('a'))]);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.reason, SkipReason.blocked);
    });

    test('refuses an item reached through a linked parent', () async {
      await write('$home/Documents/inner/secret');
      await Link(cache('a')).create('$home/Documents');
      await repository([]).moveToTrash([itemAt('${cache('a')}/inner')]);
      expect(system.trashed, isEmpty);
    });

    test('refuses a folder that gained a key after the scan', () async {
      await write('${cache('a')}/release.keystore');
      await repository([]).moveToTrash([itemAt(cache('a'))]);
      expect(system.trashed, isEmpty);
    });

    test('refuses red items and paths outside the home', () async {
      await write('${cache('a')}/f');
      await write('${root.path}/outside/f');
      await repository([]).moveToTrash([
        itemAt(cache('a'), _rule(risk: RiskLevel.red)),
        itemAt('${root.path}/outside/f'),
      ]);
      expect(system.trashed, isEmpty);
    });

    test('leaves a cache in use by a background process', () async {
      await write('${cache('a')}/f');
      system.running.add('GradleDaemon');
      final report = await repository([]).moveToTrash([
        itemAt(cache('a'), _rule(closeProcesses: ['GradleDaemon'])),
      ]);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.reason, SkipReason.appOpen);
    });

    test('leaves an app cache named after an open app', () async {
      await write('${cache('com.app')}/f');
      system.running.add('com.app');
      final report = await repository([])
          .moveToTrash([itemAt(cache('com.app'))]);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.reason, SkipReason.appOpen);
    });

    test('leaves the cache of an open app', () async {
      await write('${cache('a')}/f');
      system.running.add('com.app');
      final report = await repository([]).moveToTrash([
        itemAt(cache('a'), _rule(closeApps: ['com.app'])),
      ]);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.reason, SkipReason.appOpen);
    });
  });
}
