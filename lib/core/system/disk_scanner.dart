import 'dart:io';

import '../utils/path_guard.dart';

/// What a folder walk found.
typedef TreeInfo = ({
  int sizeBytes,
  bool hasProtected,
  bool hasSecret,
  bool unreadable,
});

/// Reads the file system without ever following symbolic links (RNF05).
final class DiskScanner {
  const DiskScanner();

  /// Existing paths matching `~/…` [pattern]. Links are never returned nor
  /// traversed. Unreadable folders go to [onUnreadable].
  Future<List<String>> expand(
    String pattern,
    String home,
    void Function(String path) onUnreadable,
  ) async {
    var found = [home];
    for (final segment in pattern.substring(2).split('/')) {
      final next = <String>[];
      for (final parent in found) {
        if (!segment.contains('*')) {
          final path = '$parent/$segment';
          if (await _isRealEntry(path)) next.add(path);
          continue;
        }
        if (!await _isDirectory(parent)) continue;
        try {
          await for (final e in Directory(parent).list(followLinks: false)) {
            if (e is! Link && matches(e.path.split('/').last, segment)) {
              next.add(e.path);
            }
          }
        } on FileSystemException {
          onUnreadable(parent);
        }
      }
      found = next;
    }
    return found..sort();
  }

  Future<TreeInfo> inspect(String path, {bool Function()? shouldStop}) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type == FileSystemEntityType.file) {
      try {
        return (
          sizeBytes: await File(path).length(),
          hasProtected: PathGuard.isProtectedName(path.split('/').last),
          hasSecret: PathGuard.isSecretName(path.split('/').last),
          unreadable: false,
        );
      } on FileSystemException {
        return (
          sizeBytes: 0,
          hasProtected: false,
          hasSecret: false,
          unreadable: true,
        );
      }
    }
    if (type != FileSystemEntityType.directory) {
      return (
        sizeBytes: 0,
        hasProtected: false,
        hasSecret: false,
        unreadable: true,
      );
    }
    var size = 0;
    var hasProtected = PathGuard.isProtectedName(path.split('/').last);
    var hasSecret = PathGuard.isSecretName(path.split('/').last);
    var unreadable = false;
    final pending = [Directory(path)];
    while (pending.isNotEmpty) {
      if (shouldStop?.call() ?? false) break;
      try {
        await for (final e in pending.removeLast().list(followLinks: false)) {
          if (PathGuard.isProtectedName(e.path.split('/').last)) {
            hasProtected = true;
          }
          if (PathGuard.isSecretName(e.path.split('/').last)) hasSecret = true;
          if (e is Directory) pending.add(e);
          if (e is File) {
            try {
              size += await e.length();
            } on FileSystemException {
              // It can vanish mid-scan: caches change while apps are open.
            }
          }
        }
      } on FileSystemException {
        unreadable = true;
      }
    }
    return (
      sizeBytes: size,
      hasProtected: hasProtected,
      hasSecret: hasSecret,
      unreadable: unreadable,
    );
  }

  /// Every folder from [root] down, with its direct children. Links are left
  /// out; [enter] says which subfolders to go into.
  Stream<(String folder, List<FileSystemEntity> children)> walk(
    String root, {
    required bool Function(String path, List<FileSystemEntity> siblings) enter,
    bool Function()? shouldStop,
  }) async* {
    if (!await _isDirectory(root)) return;
    final pending = [root];
    while (pending.isNotEmpty) {
      if (shouldStop?.call() ?? false) return;
      final folder = pending.removeLast();
      final List<FileSystemEntity> children;
      try {
        children = await Directory(folder)
            .list(followLinks: false)
            .where((e) => e is! Link)
            .toList();
      } on FileSystemException {
        continue;
      }
      yield (folder, children);
      for (final child in children.whereType<Directory>()) {
        if (enter(child.path, children)) pending.add(child.path);
      }
    }
  }

  /// False when [path] is, or is reached through, a symbolic link.
  Future<bool> isUnlinked(String path, String home) async {
    if (!await _isRealEntry(path)) return false;
    try {
      final realHome = await Directory(home).resolveSymbolicLinks();
      final real = await File(path).resolveSymbolicLinks();
      return real == '$realHome${path.substring(home.length)}';
    } on FileSystemException {
      return false;
    }
  }

  static bool matches(String name, String pattern) =>
      RegExp('^${pattern.split('*').map(RegExp.escape).join('.*')}\$')
          .hasMatch(name);

  static Future<bool> _isDirectory(String path) async =>
      await FileSystemEntity.type(path, followLinks: false) ==
      FileSystemEntityType.directory;

  static Future<bool> _isRealEntry(String path) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    return type == FileSystemEntityType.file ||
        type == FileSystemEntityType.directory;
  }
}
