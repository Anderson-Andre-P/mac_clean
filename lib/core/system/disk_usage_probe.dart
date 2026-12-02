import 'dart:io';

import '../error/app_exception.dart';

/// Space really taken on disk, by macOS itself: sparse files count what they
/// use, and links are not followed. Read-only.
class DiskUsageProbe {
  const DiskUsageProbe();

  /// Bytes under [paths]; what is missing or unreadable counts as nothing.
  Future<int> bytesOf(Iterable<String> paths) async {
    final existing = <String>[];
    for (final path in paths) {
      final type = await FileSystemEntity.type(path, followLinks: false);
      if (path.startsWith('/') && type == FileSystemEntityType.directory) {
        existing.add(path);
      }
    }
    if (existing.isEmpty) return 0;
    try {
      // It exits with an error when a folder is off limits, after
      // reporting what it could read.
      final result = await Process.run('/usr/bin/du', ['-skx', ...existing]);
      return parse('${result.stdout}');
    } on ProcessException catch (error) {
      throw StorageException('Could not measure the disk', cause: error);
    }
  }

  static int parse(String output) {
    var kilobytes = 0;
    for (final line in output.split('\n')) {
      kilobytes += int.tryParse(line.split('\t').first.trim()) ?? 0;
    }
    return kilobytes * 1024;
  }
}
