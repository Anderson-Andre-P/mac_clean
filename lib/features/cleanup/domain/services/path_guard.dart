/// The single gate every removal goes through (RNF01, RNF02, RNF05).
///
/// Pure string policy: an allow-list over the user's home. Anything it does
/// not recognise as removable is refused. Comparisons ignore case because the
/// default macOS volume does. Symbolic links are resolved by the data layer,
/// right before the removal.
final class PathGuard {
  const PathGuard({required this.home, this.protectedPaths = const []});

  final String home;

  /// Folders the user chose to never scan or remove (RF30).
  final List<String> protectedPaths;

  /// Home entries that are never removed, nor anything inside them.
  static const _blockedRoots = [
    '.ssh',
    '.gnupg',
    '.aws',
    '.config',
    'Library/Keychains',
    'Library/Mobile Documents',
    'Library/Mail',
    'Library/Messages',
    'Library/Safari',
  ];

  /// Containers whose contents may be removed, but never themselves.
  static const _keptFolders = [
    'Library/Caches',
    'Library/Logs',
    'Library/Application Support',
    'Library/Preferences',
    'Library/Containers',
    'Library/Developer',
  ];

  static const _protectedNames = {
    '.git',
    'pubspec.lock',
    'package-lock.json',
    'yarn.lock',
    'pnpm-lock.yaml',
    'podfile.lock',
    'local.properties',
    'key.properties',
  };

  static const _protectedSuffixes = ['.jks', '.keystore'];

  /// Source control, lock files and signing keys are always red.
  static bool isProtectedName(String name) {
    final lower = name.toLowerCase();
    return _protectedNames.contains(lower) ||
        _protectedSuffixes.any(lower.endsWith);
  }

  /// Whether the user asked to leave [path] alone.
  bool isUserProtected(String path) =>
      protectedPaths.any((p) => _isSameOrInside(path, p));

  bool canRemove(String path) {
    if (!_isTrustedHome || !_isNormalized(path) || !_isInside(path, home)) {
      return false;
    }
    final relative = path.substring(home.length + 1);
    final segments = relative.split('/');
    if (segments.length < 2) return false;
    if (segments.any(isProtectedName)) return false;
    if (_blockedRoots.any((r) => _isSameOrInside(relative, r))) return false;
    if (_keptFolders.any((k) => _isSameOrInside(k, relative))) return false;
    return !protectedPaths.any(
      (p) => _isSameOrInside(path, p) || _isSameOrInside(p, path),
    );
  }

  /// An empty or too short home would turn the allow-list into the whole disk.
  bool get _isTrustedHome =>
      _isNormalized(home) && home.substring(1).split('/').length >= 2;

  static bool _isNormalized(String path) =>
      path.startsWith('/') &&
      path
          .substring(1)
          .split('/')
          .every((s) => s.isNotEmpty && s != '.' && s != '..');

  static bool _isInside(String path, String parent) =>
      path.toLowerCase().startsWith('${parent.toLowerCase()}/');

  static bool _isSameOrInside(String path, String parent) =>
      path.toLowerCase() == parent.toLowerCase() || _isInside(path, parent);
}
