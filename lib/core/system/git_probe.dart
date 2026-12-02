import 'dart:io';

/// Tells generated folders from committed ones, so source code is never
/// removed because its folder happens to be called `build`.
class GitProbe {
  const GitProbe();

  /// Whether [path] holds files under version control. Anything it cannot
  /// find out counts as tracked.
  Future<bool> isTracked(String path) async {
    if (!await _isInRepository(path)) return false;
    try {
      // Without the developer tools /usr/bin/git opens an installer.
      final tools = await Process.run('/usr/bin/xcode-select', ['-p']);
      if (tools.exitCode != 0) return true;
      final slash = path.lastIndexOf('/');
      final result = await Process.run('/usr/bin/git', [
        // Repositories are not trusted to run their own helpers.
        '-c',
        'core.fsmonitor=false',
        '-C',
        path.substring(0, slash),
        'ls-files',
        '--',
        ':(literal)${path.substring(slash + 1)}',
      ]);
      return result.exitCode != 0 || '${result.stdout}'.trim().isNotEmpty;
    } on ProcessException {
      return true;
    }
  }

  Future<bool> _isInRepository(String path) async {
    var folder = path;
    while (folder.lastIndexOf('/') > 0) {
      folder = folder.substring(0, folder.lastIndexOf('/'));
      final type = await FileSystemEntity.type('$folder/.git');
      if (type != FileSystemEntityType.notFound) return true;
    }
    return false;
  }
}
