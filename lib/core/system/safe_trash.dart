import '../error/app_exception.dart';
import '../utils/path_guard.dart';
import '../utils/skip_reason.dart';
import 'disk_scanner.dart';
import 'system_gateway.dart';

/// The only way to the Trash: every feature removes through here. Checks
/// everything again right before moving, because the disk may have changed
/// since the scan (RNF05).
class SafeTrash {
  const SafeTrash({
    required this._guard,
    required this._scanner,
    required this._system,
  });

  final PathGuard _guard;
  final DiskScanner _scanner;
  final SystemGateway _system;

  /// Moves user data at [path]; `null` means it was moved. [owners] are the
  /// bundle ids that must be closed; [processes], names that must have ended.
  ///
  /// [generated] folders may hold lock files of downloaded packages, but never
  /// source control or keys. [check] is one more condition of the caller.
  Future<SkipReason?> move(
    String path, {
    List<String> owners = const [],
    List<String> processes = const [],
    bool generated = false,
    Future<bool> Function()? check,
  }) => _move(path, owners, processes: processes, () async {
    if (!_guard.canRemove(path)) return false;
    if (!await _scanner.isUnlinked(path, _guard.home)) return false;
    final info = await _scanner.inspect(path);
    if (info.unreadable) return false;
    if (generated ? info.hasSecret : info.hasProtected) return false;
    return check == null || await check();
  });

  /// Moves an app the user installed. Its contents are the vendor's, so they
  /// are not searched for source code or keys.
  Future<SkipReason?> moveApp(String path, {required String bundleId}) =>
      _move(path, [bundleId], () async {
        final root = _guard.appRootOf(path);
        return root != null &&
            PathGuard.isRemovableBundle(bundleId) &&
            await _scanner.isUnlinked(path, root);
      });

  Future<SkipReason?> _move(
    String path,
    List<String> owners,
    Future<bool> Function() isSafe, {
    List<String> processes = const [],
  }) async {
    try {
      if (owners.isNotEmpty && await _system.isAnyRunning(owners)) {
        return SkipReason.appOpen;
      }
      if (processes.isNotEmpty && await _system.isProcessRunning(processes)) {
        return SkipReason.appOpen;
      }
      if (!await isSafe()) return SkipReason.blocked;
      await _system.moveToTrash(path);
      return null;
    } on AppException {
      return SkipReason.failed;
    }
  }
}
