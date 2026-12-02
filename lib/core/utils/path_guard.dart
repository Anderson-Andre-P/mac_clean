/// The single gate every removal goes through (RNF01, RNF02, RNF05).
///
/// Pure string policy: an allow-list over the user's home. Anything it does
/// not recognise as removable is refused. Comparisons ignore case because the
/// default macOS volume does. Symbolic links are resolved by the data layer,
/// right before the removal.
final class PathGuard {
  const PathGuard({
    required this.home,
    this.applications = '/Applications',
    this.protectedPaths = const [],
    this.ownBundle,
  });

  final String home;

  /// Where every user's apps are installed.
  final String applications;

  /// Folders the user chose to never scan or remove (RF30).
  final List<String> protectedPaths;

  /// This app, wherever it is running from.
  final String? ownBundle;

  /// The app bundle that holds [executable], if any.
  static String? bundleOf(String executable) {
    const inside = '.app/Contents/MacOS/';
    final end = executable.lastIndexOf(inside);
    return end < 0 ? null : executable.substring(0, end + '.app'.length);
  }

  /// Whether [path] is this app, inside it or holds it.
  bool _touchesOwnBundle(String path) {
    final bundle = ownBundle;
    return bundle != null &&
        (_isSameOrInside(path, bundle) || _isSameOrInside(bundle, path));
  }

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

  static const _secretNames = {'.git', 'local.properties', 'key.properties'};

  static const _lockNames = {
    'pubspec.lock',
    'package-lock.json',
    'yarn.lock',
    'pnpm-lock.yaml',
    'podfile.lock',
  };

  static const _protectedSuffixes = ['.jks', '.keystore'];

  /// Source control, lock files and signing keys are always red.
  static bool isProtectedName(String name) =>
      isSecretName(name) || _lockNames.contains(name.toLowerCase());

  /// Source control and keys: not even inside a generated folder. Lock files
  /// there belong to downloaded packages.
  static bool isSecretName(String name) {
    final lower = name.toLowerCase();
    return _secretNames.contains(lower) ||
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
    if (_touchesOwnBundle(path)) return false;
    if (_keptFolders.any((k) => _isSameOrInside(k, relative))) return false;
    return !protectedPaths.any(
      (p) => _isSameOrInside(path, p) || _isSameOrInside(p, path),
    );
  }

  /// An empty or too short home would turn the allow-list into the whole disk.
  bool get _isTrustedHome =>
      _isNormalized(home) && home.substring(1).split('/').length >= 2;

  /// Folder of apps that directly holds the bundle at [path], or `null` when
  /// [path] is not an app the user may uninstall.
  String? appRootOf(String path) {
    if (!_isTrustedHome || !_isNormalized(path)) return null;
    if (!path.endsWith('.app') || _touchesOwnBundle(path)) return null;
    if (protectedPaths.any(
      (p) => _isSameOrInside(path, p) || _isSameOrInside(p, path),
    )) {
      return null;
    }
    for (final root in [applications, '$home/Applications']) {
      if (_isInside(path, root) &&
          !path.substring(root.length + 1).contains('/')) {
        return root;
      }
    }
    return null;
  }

  static const ownBundleId = 'com.macclean.app';
  static const _xcode = 'com.apple.dt.Xcode';
  static final _bundleId = RegExp(r'^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)+$');

  /// Whether [id] is a well-formed bundle id: it becomes part of paths.
  static bool isBundleId(String id) => _bundleId.hasMatch(id);

  /// Apps that come with macOS, and this one, are never uninstalled. Xcode is
  /// Apple's, but the user installs it.
  static bool isRemovableBundle(String id) =>
      isBundleId(id) &&
      id != ownBundleId &&
      (id == _xcode || !id.toLowerCase().startsWith('com.apple.'));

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
