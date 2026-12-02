import 'dart:io';

import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/disk_scanner.dart';
import 'package:mac_clean/core/system/safe_trash.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';
import 'package:mac_clean/features/apps/data/repositories/apps_repository_impl.dart';
import 'package:mac_clean/features/apps/domain/entities/app_file.dart';
import 'package:mac_clean/features/apps/domain/entities/installed_app.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records instead of removing (RNF21).
class _FakeSystem implements SystemGateway {
  List<NativeApp> apps = [];
  final trashed = <String>[];
  final failing = <String>{};
  final running = <String>{};

  @override
  Future<List<NativeApp>> installedApps() async => apps;

  @override
  Future<void> moveToTrash(String path) async {
    if (failing.contains(path)) throw const StorageException('denied');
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
  Future<DiskCapacity> diskSpace() async => (total: 1, free: 1);

  @override
  Future<void> openTrash() async {}
}

void main() {
  const id = 'us.zoom.xos';
  late Directory root;
  late String home;
  late String applications;
  late _FakeSystem system;
  late AppsRepositoryImpl repository;
  late InstalledApp zoom;

  Future<void> write(String path, [int bytes = 10]) async {
    await File(path).create(recursive: true);
    await File(path).writeAsBytes(List.filled(bytes, 0));
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mac_clean_apps');
    final real = await root.resolveSymbolicLinks();
    home = '$real/home';
    applications = '$real/Applications';
    await Directory('$home/Library').create(recursive: true);
    await write('$applications/Zoom.app/Contents/bin', 100);
    system = _FakeSystem();
    const scanner = DiskScanner();
    final guard = PathGuard(home: home, applications: applications);
    repository = AppsRepositoryImpl(
      guard: guard,
      scanner: scanner,
      system: system,
      trash: SafeTrash(guard: guard, scanner: scanner, system: system),
    );
    zoom = InstalledApp(
      path: '$applications/Zoom.app',
      bundleId: id,
      name: 'Zoom',
      canUninstall: true,
    );
  });

  tearDown(() => root.delete(recursive: true));

  String lib(String path) => '$home/Library/$path';

  group('list', () {
    test('only lets the user uninstall what the user installed', () async {
      NativeApp app(String path, String id) =>
          (path: path, bundleId: id, name: 'x', lastUsed: null);
      system.apps = [
        app('$applications/Zoom.app', id),
        app('$applications/Mail.app', 'com.apple.mail'),
        app('$applications/Mac Clean.app', 'com.macclean.app'),
        app('/System/Applications/Chess.app', 'org.chess'),
      ];
      final apps = await repository.list();
      expect(
        [for (final a in apps) a.canUninstall],
        [true, false, false, false],
      );
    });
  });

  group('inspect', () {
    test('finds leftovers by bundle id; only safe ones preselected', () async {
      await write('${lib('Caches')}/$id/f', 20);
      await write('${lib('Preferences')}/$id.plist', 5);
      await write('${lib('Application Support')}/$id/f', 30);
      await write('${lib('Application Support')}/Zoom/f', 99);
      await write('${lib('Caches')}/$id.other/f', 99);
      final details = await repository.inspect(zoom);
      expect(
        {for (final f in details.files) f.kind: f.isPreselected},
        {
          AppFileKind.app: true,
          AppFileKind.cache: true,
          AppFileKind.preferences: false,
          AppFileKind.data: false,
        },
      );
      expect(details.appBytes, 100);
      expect(details.otherBytes, 55);
      expect(details.caches.single.path, '${lib('Caches')}/$id');
    });

    test('data with source control or keys is red', () async {
      await write('${lib('Application Support')}/$id/repo/.git/config');
      final details = await repository.inspect(zoom);
      expect(details.files.last.risk, RiskLevel.red);
      expect(details.files.last.isSelectable, isFalse);
    });

    test('ignores linked leftovers', () async {
      await write('$home/Documents/secret');
      await Directory(lib('Caches')).create();
      await Link('${lib('Caches')}/$id').create('$home/Documents');
      expect((await repository.inspect(zoom)).files, hasLength(1));
    });

    test('a hostile bundle id reaches no other folder', () async {
      await write('$home/Documents/secret');
      final evil = InstalledApp(
        path: zoom.path,
        bundleId: '../../Documents',
        name: 'x',
        canUninstall: true,
      );
      expect((await repository.inspect(evil)).files, hasLength(1));
    });

    test('an id without a vendor matches no shared folder', () async {
      await write('${lib('Caches')}/Google/f');
      final app = InstalledApp(
        path: zoom.path,
        bundleId: 'Google',
        name: 'x',
        canUninstall: true,
      );
      expect((await repository.inspect(app)).files, hasLength(1));
    });

    test('a system app is red and shows only caches and logs', () async {
      await write('${lib('Caches')}/com.apple.mail/f');
      await write('${lib('Preferences')}/com.apple.mail.plist');
      final details = await repository.inspect(
        InstalledApp(
          path: zoom.path,
          bundleId: 'com.apple.mail',
          name: 'Mail',
          canUninstall: false,
        ),
      );
      expect(details.files.first.risk, RiskLevel.red);
      expect(
        [for (final f in details.files) f.kind],
        [AppFileKind.app, AppFileKind.cache],
      );
    });
  });

  group('moveToTrash', () {
    test('moves the app first, then the chosen leftovers', () async {
      await write('${lib('Caches')}/$id/f');
      await write('${lib('Preferences')}/$id.plist');
      final details = await repository.inspect(zoom);
      final report = await repository.moveToTrash(zoom, [
        for (final f in details.files.reversed)
          if (f.isPreselected) f,
      ]);
      expect(system.trashed, [zoom.path, '${lib('Caches')}/$id']);
      expect(report.removedApp, isTrue);
    });

    test('clearing the cache leaves the app', () async {
      await write('${lib('Caches')}/$id/f');
      final details = await repository.inspect(zoom);
      final report = await repository.moveToTrash(zoom, details.caches);
      expect(system.trashed, ['${lib('Caches')}/$id']);
      expect(report.removedApp, isFalse);
    });

    test('when the app cannot be moved, its data stays', () async {
      await write('${lib('Caches')}/$id/f');
      system.failing.add(zoom.path);
      final details = await repository.inspect(zoom);
      final report = await repository.moveToTrash(zoom, details.files);
      expect(system.trashed, isEmpty);
      expect({for (final (_, r) in report.skipped) r}, {SkipReason.failed});
    });

    test('an open app keeps everything', () async {
      await write('${lib('Caches')}/$id/f');
      system.running.add(id);
      final details = await repository.inspect(zoom);
      final report = await repository.moveToTrash(zoom, details.files);
      expect(system.trashed, isEmpty);
      expect({for (final (_, r) in report.skipped) r}, {SkipReason.appOpen});
    });

    test('an open app keeps its cache', () async {
      await write('${lib('Caches')}/$id/f');
      system.running.add(id);
      final details = await repository.inspect(zoom);
      final report = await repository.moveToTrash(zoom, details.caches);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.$2, SkipReason.appOpen);
    });

    test('refuses an app outside the applications folders', () async {
      final path = '$home/Documents/Zoom.app';
      await write('$path/f');
      final app = InstalledApp(
        path: path,
        bundleId: id,
        name: 'Zoom',
        canUninstall: true,
      );
      final report = await repository.moveToTrash(app, [
        AppFile(
          path: path,
          kind: AppFileKind.app,
          risk: RiskLevel.amber,
          sizeBytes: 1,
        ),
      ]);
      expect(system.trashed, isEmpty);
      expect(report.skipped.single.$2, SkipReason.blocked);
    });

    test('refuses files that are not of the app, and red ones', () async {
      await write('$home/Documents/thesis/f');
      await write('${lib('Caches')}/$id/f');
      AppFile file(String path, AppFileKind kind, RiskLevel risk) =>
          AppFile(path: path, kind: kind, risk: risk, sizeBytes: 1);
      final report = await repository.moveToTrash(zoom, [
        file('$home/Documents/thesis', AppFileKind.data, RiskLevel.amber),
        file('${lib('Caches')}/$id', AppFileKind.cache, RiskLevel.red),
      ]);
      expect(system.trashed, isEmpty);
      expect(report.skipped, hasLength(2));
    });

    test('refuses another bundle as the app', () async {
      await write('$applications/Other.app/f');
      await repository.moveToTrash(zoom, [
        AppFile(
          path: '$applications/Other.app',
          kind: AppFileKind.app,
          risk: RiskLevel.amber,
          sizeBytes: 1,
        ),
      ]);
      expect(system.trashed, isEmpty);
    });

    test('refuses a system app even if marked as removable', () async {
      final mail = InstalledApp(
        path: zoom.path,
        bundleId: 'com.apple.mail',
        name: 'Mail',
        canUninstall: true,
      );
      final details = await repository.inspect(mail);
      await repository.moveToTrash(mail, details.files);
      expect(system.trashed, isEmpty);
    });

    test('refuses an app swapped for a link', () async {
      final link = '$applications/Link.app';
      await Link(link).create(zoom.path);
      final app = InstalledApp(
        path: link,
        bundleId: id,
        name: 'Link',
        canUninstall: true,
      );
      await repository.moveToTrash(app, [
        AppFile(
          path: link,
          kind: AppFileKind.app,
          risk: RiskLevel.amber,
          sizeBytes: 1,
        ),
      ]);
      expect(system.trashed, isEmpty);
    });
  });
}
