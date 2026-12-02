import 'dart:io';

import '../../../../core/error/app_exception.dart';
import '../../../../core/system/disk_scanner.dart';
import '../../../../core/system/disk_usage_probe.dart';
import '../../../../core/system/git_probe.dart';
import '../../../../core/system/safe_trash.dart';
import '../../../../core/system/simulator_tool.dart';
import '../../../../core/utils/path_guard.dart';
import '../../../../core/utils/risk_level.dart';
import '../../../../core/utils/skip_reason.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/inventory_kind.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/project_rules.dart';

final class InventoryRepositoryImpl implements InventoryRepository {
  const InventoryRepositoryImpl({
    required this._guard,
    required this._scanner,
    required this._trash,
    required this._git,
    required this._simulatorTool,
    required this._usage,
    required this._projectFolders,
    required this._idleDays,
    required this._largeFileBytes,
    required this._oldDownloadDays,
    this._now = DateTime.now,
  });

  static const _duplicateBytes = 10 * 1000 * 1000;
  static const _emulatorProcess = ['qemu-system'];
  static const _installers = {'.dmg', '.pkg', '.iso', '.xip', '.zip'};
  static const _packages = {'.apk', '.aab'};

  /// Folders macOS treats as one document.
  static const _bundles = {
    '.app',
    '.photoslibrary',
    '.musiclibrary',
    '.tvlibrary',
    '.fcpbundle',
    '.imovielibrary',
    '.logicx',
    '.band',
    '.sparsebundle',
    '.xcarchive',
  };

  final PathGuard _guard;
  final DiskScanner _scanner;
  final SafeTrash _trash;
  final GitProbe _git;
  final SimulatorTool _simulatorTool;
  final DiskUsageProbe _usage;
  final List<String> Function() _projectFolders;
  final int Function() _idleDays;
  final int Function() _largeFileBytes;
  final int Function() _oldDownloadDays;
  final DateTime Function() _now;

  @override
  Future<List<InventoryItem>> search(
    InventoryKind kind,
    SearchCancellation cancellation,
  ) => switch (kind) {
    InventoryKind.projects => _projects(cancellation),
    InventoryKind.packages => _files(
      [..._looseFolders, ..._projectFolders()],
      _packages,
      InventoryType.package,
      cancellation,
      insideProjects: true,
    ),
    InventoryKind.emulators => _emulators(),
    InventoryKind.simulators => _simulators(cancellation),
    InventoryKind.largeFiles => _largeFiles(cancellation),
    InventoryKind.duplicates => _duplicates(cancellation),
    InventoryKind.oldDownloads => _oldDownloads(cancellation),
    InventoryKind.installers => _files(
      _looseFolders,
      _installers,
      InventoryType.installer,
      cancellation,
    ),
  };

  List<String> get _looseFolders => [
    for (final name in const ['Downloads', 'Desktop', 'Documents'])
      '${_guard.home}/$name',
  ];

  // Projects ---------------------------------------------------------------

  Future<List<InventoryItem>> _projects(SearchCancellation cancellation) async {
    final items = <InventoryItem>[];
    final seen = <String>{};
    for (final root in _projectFolders()) {
      final folders = _scanner.walk(
        root,
        shouldStop: () => cancellation.isCancelled,
        enter: (path, siblings) =>
            _canEnter(path) &&
            !ProjectRules.generatedBeside(
              siblings.whereType<File>().map((f) => _name(f.path)),
            ).contains(_name(path)),
      );
      await for (final (folder, children) in folders) {
        final files = [
          for (final f in children.whereType<File>()) _name(f.path),
        ];
        final generated = ProjectRules.generatedBeside(files);
        if (generated.isEmpty) continue;
        final modified = await _lastActivity(folder, files);
        for (final child in children.whereType<Directory>()) {
          final name = _name(child.path);
          if (!generated.contains(name) || !seen.add(child.path)) continue;
          if (_guard.isUserProtected(child.path)) continue;
          final info = await _scanner.inspect(
            child.path,
            shouldStop: () => cancellation.isCancelled,
          );
          if (cancellation.isCancelled) return items;
          if (info.sizeBytes == 0) continue;
          final blocked =
              info.hasSecret ||
              info.unreadable ||
              !_guard.canRemove(child.path) ||
              await _git.isTracked(child.path);
          final idle =
              modified != null &&
              _now().difference(modified).inDays > _idleDays();
          items.add(
            InventoryItem(
              paths: [child.path],
              type: ProjectRules.dependencies.contains(name)
                  ? InventoryType.dependencies
                  : InventoryType.build,
              group: folder,
              sizeBytes: info.sizeBytes,
              risk: blocked
                  ? RiskLevel.red
                  : idle
                  ? RiskLevel.green
                  : RiskLevel.amber,
              modified: modified,
            ),
          );
        }
      }
    }
    return items;
  }

  /// Newest of the project's marker files and of its last git operation.
  Future<DateTime?> _lastActivity(String folder, List<String> files) async {
    DateTime? newest;
    for (final path in [
      for (final file in files) '$folder/$file',
      '$folder/.git/logs/HEAD',
      '$folder/lib',
      '$folder/src',
    ]) {
      final stat = await FileStat.stat(path);
      if (stat.type == FileSystemEntityType.notFound) continue;
      if (newest == null || stat.modified.isAfter(newest)) {
        newest = stat.modified;
      }
    }
    return newest;
  }

  Future<bool> _isGenerated(String path) async {
    final parent = path.substring(0, path.lastIndexOf('/'));
    for (final marker in ProjectRules.markersOf(_name(path))) {
      final type = await FileSystemEntity.type(
        '$parent/$marker',
        followLinks: false,
      );
      if (type == FileSystemEntityType.file) {
        return !await _git.isTracked(path);
      }
    }
    return false;
  }

  // Files ------------------------------------------------------------------

  /// Personal folders: hidden ones, the Library and document bundles stay out.
  bool _canEnter(String path) {
    final name = _name(path);
    return !name.startsWith('.') &&
        path != '${_guard.home}/Library' &&
        !_bundles.any(name.toLowerCase().endsWith) &&
        !_guard.isUserProtected(path);
  }

  Stream<(File, FileStat)> _walkFiles(
    Iterable<String> roots,
    SearchCancellation cancellation, {
    required bool insideProjects,
  }) async* {
    final seen = <String>{};
    for (final root in roots) {
      if (_guard.isUserProtected(root)) continue;
      final folders = _scanner.walk(
        root,
        shouldStop: () => cancellation.isCancelled,
        enter: (path, siblings) =>
            _canEnter(path) && _name(path) != 'node_modules',
      );
      final projects = <String>[];
      await for (final (folder, children) in folders) {
        if (!insideProjects) {
          // Source code is not a candidate, at any depth of its repository.
          if (children.any((e) => _name(e.path) == '.git')) {
            projects.add(folder);
          }
          if (projects.any((p) => folder == p || folder.startsWith('$p/'))) {
            continue;
          }
        }
        for (final file in children.whereType<File>()) {
          if (cancellation.isCancelled) return;
          if (!seen.add(file.path) || !_guard.canRemove(file.path)) continue;
          yield (file, await file.stat());
        }
      }
    }
  }

  Future<List<InventoryItem>> _files(
    Iterable<String> roots,
    Set<String> extensions,
    InventoryType type,
    SearchCancellation cancellation, {
    bool insideProjects = false,
  }) async {
    final items = <InventoryItem>[];
    final files = _walkFiles(
      roots,
      cancellation,
      insideProjects: insideProjects,
    );
    await for (final (file, stat) in files) {
      if (extensions.any(file.path.toLowerCase().endsWith)) {
        items.add(_fileItem(file, stat, type));
      }
    }
    return items;
  }

  Future<List<InventoryItem>> _largeFiles(
    SearchCancellation cancellation,
  ) async {
    final largeBytes = _largeFileBytes();
    final items = <InventoryItem>[];
    final files = _walkFiles(
      [_guard.home],
      cancellation,
      insideProjects: false,
    );
    await for (final (file, stat) in files) {
      if (stat.size >= largeBytes) {
        items.add(_fileItem(file, stat, InventoryType.file));
      }
    }
    return items;
  }

  String get _downloads => '${_guard.home}/Downloads';

  Future<List<InventoryItem>> _oldDownloads(
    SearchCancellation cancellation,
  ) async {
    final days = _oldDownloadDays();
    final items = <InventoryItem>[];
    final files = _walkFiles([_downloads], cancellation, insideProjects: false);
    await for (final (file, stat) in files) {
      if (_name(file.path).startsWith('.')) continue;
      if (_now().difference(stat.modified).inDays > days) {
        items.add(_fileItem(file, stat, InventoryType.download));
      }
    }
    return items;
  }

  InventoryItem _fileItem(File file, FileStat stat, InventoryType type) =>
      InventoryItem(
        paths: [file.path],
        type: type,
        group: file.parent.path,
        sizeBytes: stat.size,
        risk: RiskLevel.amber,
        modified: stat.modified,
      );

  Future<List<InventoryItem>> _duplicates(
    SearchCancellation cancellation,
  ) async {
    final bySize = <int, List<(File, FileStat)>>{};
    final files = _walkFiles(
      [_guard.home],
      cancellation,
      insideProjects: false,
    );
    await for (final (file, stat) in files) {
      if (stat.size >= _duplicateBytes) {
        bySize.putIfAbsent(stat.size, () => []).add((file, stat));
      }
    }
    final items = <InventoryItem>[];
    for (final candidates in bySize.values) {
      final sets = <List<(File, FileStat)>>[];
      for (final candidate in candidates) {
        if (cancellation.isCancelled) return items;
        var placed = false;
        for (final set in sets) {
          if (await _sameContent(set.first.$1.path, candidate.$1.path)) {
            set.add(candidate);
            placed = true;
            break;
          }
        }
        if (!placed) sets.add([candidate]);
      }
      for (final set in sets.where((s) => s.length > 1)) {
        final paths = [for (final (file, _) in set) file.path];
        for (final (file, stat) in set) {
          items.add(
            InventoryItem(
              paths: [file.path],
              type: InventoryType.duplicate,
              group: paths.first,
              sizeBytes: stat.size,
              risk: RiskLevel.amber,
              modified: stat.modified,
              twins: [
                for (final p in paths)
                  if (p != file.path) p,
              ],
            ),
          );
        }
      }
    }
    return items;
  }

  /// Byte by byte: a hash could be enough to list, never to remove.
  Future<bool> _sameContent(String a, String b) async {
    RandomAccessFile? left;
    RandomAccessFile? right;
    try {
      left = await File(a).open();
      right = await File(b).open();
      if (await left.length() != await right.length()) return false;
      const chunk = 1 << 20;
      while (true) {
        final x = await left.read(chunk);
        final y = await right.read(chunk);
        if (x.length != y.length) return false;
        for (var i = 0; i < x.length; i++) {
          if (x[i] != y[i]) return false;
        }
        if (x.isEmpty) return true;
      }
    } on FileSystemException {
      return false;
    } finally {
      await left?.close();
      await right?.close();
    }
  }

  /// Whether another real copy of [item] still exists.
  Future<bool> _hasTwin(InventoryItem item) async {
    for (final twin in item.twins) {
      if (twin == item.path) continue;
      if (!await _scanner.isUnlinked(twin, _guard.home)) continue;
      if (await _sameContent(item.path, twin)) return true;
    }
    return false;
  }

  // Emulators --------------------------------------------------------------

  String get _avdFolder => '${_guard.home}/.android/avd';

  Future<List<InventoryItem>> _emulators() async {
    final folders = await _scanner.expand(
      '~/.android/avd/*.avd',
      _guard.home,
      (_) {},
    );
    final items = <InventoryItem>[];
    for (final folder in folders) {
      if (!_guard.canRemove(folder)) continue;
      final info = await _scanner.inspect(folder);
      final name = _name(folder).substring(0, _name(folder).length - 4);
      final ini = '$_avdFolder/$name.ini';
      final blocked = info.hasSecret || info.unreadable;
      items.add(
        InventoryItem(
          paths: [folder, if (await FileSystemEntity.isFile(ini)) ini],
          type: InventoryType.emulator,
          group: name,
          sizeBytes: info.sizeBytes,
          risk: blocked ? RiskLevel.red : RiskLevel.amber,
          modified: (await FileStat.stat(folder)).modified,
        ),
      );
      final data = await _existing(_emulatorData(folder));
      var dataBytes = 0;
      for (final path in data) {
        dataBytes += (await _scanner.inspect(path)).sizeBytes;
      }
      if (dataBytes > 0) {
        items.add(
          InventoryItem(
            paths: data,
            type: InventoryType.emulatorData,
            group: name,
            sizeBytes: dataBytes,
            risk: blocked ? RiskLevel.red : RiskLevel.amber,
          ),
        );
      }
      for (final cache in _emulatorCaches(folder)) {
        final size = (await _scanner.inspect(cache)).sizeBytes;
        if (size == 0) continue;
        items.add(
          InventoryItem(
            paths: [cache],
            type: InventoryType.emulatorCache,
            group: name,
            sizeBytes: size,
            risk: RiskLevel.green,
          ),
        );
      }
    }
    return items;
  }

  /// Only the cache partition: user data and snapshots are other files.
  static List<String> _emulatorCaches(String folder) => [
    '$folder/cache.img',
    '$folder/cache.img.qcow2',
  ];

  /// What the emulator builds again on its next start, as with a wipe.
  /// Snapshots go first: one must never outlive the data it belongs to. The
  /// settings and the SD card are other files, and stay.
  static List<String> _emulatorData(String folder) => [
    '$folder/snapshots',
    ..._emulatorCaches(folder),
    '$folder/encryptionkey.img.qcow2',
    '$folder/encryptionkey.img',
    '$folder/userdata-qemu.img.qcow2',
    '$folder/userdata-qemu.img',
  ];

  static Future<List<String>> _existing(List<String> paths) async => [
    for (final path in paths)
      if (await FileSystemEntity.type(path, followLinks: false) !=
          FileSystemEntityType.notFound)
        path,
  ];

  /// The files are read again: an interrupted reset can be finished.
  Future<SkipReason?> _resetEmulator(String name) async {
    if (name.isEmpty || name.contains('/')) return SkipReason.blocked;
    final paths = await _existing(_emulatorData('$_avdFolder/$name.avd'));
    if (paths.isEmpty) return SkipReason.blocked;
    for (final path in paths) {
      final reason = await _trash.move(
        path,
        processes: _emulatorProcess,
        generated: true,
      );
      if (reason != null) return reason;
    }
    return null;
  }

  bool _isEmulator(InventoryItem item) {
    final folder = '$_avdFolder/${item.group}.avd';
    if (item.group.isEmpty || item.group.contains('/')) return false;
    if (item.type == InventoryType.emulatorCache) {
      return item.paths.length == 1 &&
          _emulatorCaches(folder).contains(item.path);
    }
    return item.path == folder &&
        item.paths.skip(1).every((p) => p == '$_avdFolder/${item.group}.ini');
  }

  // Simulators -------------------------------------------------------------

  Future<List<InventoryItem>> _simulators(
    SearchCancellation cancellation,
  ) async {
    final items = <InventoryItem>[];
    for (final simulator in await _simulatorTool.list()) {
      if (cancellation.isCancelled) return items;
      if (!_guard.canRemove(simulator.path)) continue;
      items.add(
        InventoryItem(
          paths: [simulator.path],
          type: InventoryType.simulator,
          group: '${simulator.name} · ${simulator.runtime}',
          sizeBytes: await _usage.bytesOf([simulator.path]),
          risk: RiskLevel.amber,
        ),
      );
    }
    return items..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
  }

  // Removal ----------------------------------------------------------------

  @override
  Future<SkipReason?> remove(InventoryItem item) async {
    try {
      if (!item.isRemovable) return SkipReason.blocked;
      switch (item.type) {
        case InventoryType.build || InventoryType.dependencies:
          return await _trash.move(
            item.path,
            generated: true,
            check: () => _isGenerated(item.path),
          );
        case InventoryType.simulator:
          return await _simulatorTool.delete(_name(item.path));
        case InventoryType.emulatorData:
          return await _resetEmulator(item.group);
        case InventoryType.emulator || InventoryType.emulatorCache:
          if (!_isEmulator(item)) return SkipReason.blocked;
          final reason = await _trash.move(
            item.path,
            processes: _emulatorProcess,
            generated: true,
          );
          if (reason != null) return reason;
          // The emulator is gone; its registration alone is harmless.
          for (final path in item.paths.skip(1)) {
            await _trash.move(path);
          }
          return null;
        case InventoryType.duplicate:
          return await _trash.move(
            item.path,
            check: () async =>
                await _isLooseFile(item.path) && await _hasTwin(item),
          );
        case InventoryType.package:
          return await _moveFile(item.path, _packages);
        case InventoryType.installer:
          return await _moveFile(item.path, _installers);
        case InventoryType.download:
          if (!item.path.startsWith('$_downloads/')) return SkipReason.blocked;
          return await _moveFile(item.path, const {''});
        case InventoryType.file:
          return await _moveFile(item.path, const {''});
      }
    } on FileSystemException catch (error) {
      throw StorageException('Could not move the item', cause: error);
    }
  }

  Future<SkipReason?> _moveFile(String path, Set<String> extensions) =>
      _trash.move(
        path,
        check: () async =>
            extensions.any(path.toLowerCase().endsWith) &&
            await _isLooseFile(path),
      );

  /// A file that is not part of committed source code.
  Future<bool> _isLooseFile(String path) async =>
      await FileSystemEntity.type(path, followLinks: false) ==
          FileSystemEntityType.file &&
      !await _git.isTracked(path);

  static String _name(String path) => path.split('/').last;
}
