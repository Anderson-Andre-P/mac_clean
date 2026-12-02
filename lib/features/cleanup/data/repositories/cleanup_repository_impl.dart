import '../../../../core/error/app_exception.dart';
import '../../domain/entities/clean_category.dart';
import '../../domain/entities/clean_item.dart';
import '../../domain/entities/clean_report.dart';
import '../../domain/entities/clean_rule.dart';
import '../../domain/entities/disk_space.dart';
import '../../domain/entities/risk_level.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/cleanup_repository.dart';
import '../../domain/services/path_guard.dart';
import '../datasources/disk_scanner.dart';
import '../datasources/system_gateway.dart';

final class CleanupRepositoryImpl implements CleanupRepository {
  const CleanupRepositoryImpl({
    required this._loadRules,
    required this._guard,
    required this._scanner,
    required this._system,
  });

  final Future<List<CleanRule>> Function() _loadRules;
  final PathGuard _guard;
  final DiskScanner _scanner;
  final SystemGateway _system;

  @override
  Future<ScanResult> scan({
    required Set<CleanCategory> categories,
    required ScanCancellation cancellation,
    void Function(CleanItem item)? onItem,
  }) async {
    final items = <CleanItem>[];
    final unreadable = <String>{};
    final seen = <String>{};

    ScanResult result() => ScanResult(
      items: items,
      unreadable: unreadable.toList(),
      cancelled: cancellation.isCancelled,
    );

    for (final rule in await _loadRules()) {
      if (!categories.contains(rule.category) || rule.risk == RiskLevel.red) {
        continue;
      }
      for (final pattern in rule.paths) {
        final paths = await _scanner.expand(
          pattern,
          _guard.home,
          unreadable.add,
        );
        for (final path in paths) {
          if (cancellation.isCancelled) return result();
          if (!_isListed(path, rule) || !seen.add(path)) continue;
          final info = await _scanner.inspect(
            path,
            shouldStop: () => cancellation.isCancelled,
          );
          if (cancellation.isCancelled) return result();
          // An unreadable folder cannot be proven free of protected files.
          if (info.unreadable) unreadable.add(path);
          if (info.unreadable || info.hasProtected || info.sizeBytes == 0) {
            continue;
          }
          final item = CleanItem(
            path: path,
            sizeBytes: info.sizeBytes,
            rule: rule,
          );
          items.add(item);
          onItem?.call(item);
        }
      }
    }
    return result();
  }

  bool _isListed(String path, CleanRule rule) =>
      _guard.canRemove(path) &&
      !rule.excludes.any((e) => DiskScanner.matches(path.split('/').last, e));

  @override
  Future<CleanReport> moveToTrash(List<CleanItem> items) async {
    final moved = <CleanItem>[];
    final skipped = <SkippedItem>[];
    for (final item in items) {
      try {
        final owners = _ownersOf(item);
        if (owners.isNotEmpty && await _system.isAnyRunning(owners)) {
          skipped.add(SkippedItem(item, SkipReason.appOpen));
        } else if (!await _isStillSafe(item)) {
          skipped.add(SkippedItem(item, SkipReason.blocked));
        } else {
          await _system.moveToTrash(item.path);
          moved.add(item);
        }
      } on AppException {
        skipped.add(SkippedItem(item, SkipReason.failed));
      }
    }
    return CleanReport(moved: moved, skipped: skipped);
  }

  /// App cache folders are named after the bundle id of their app.
  static List<String> _ownersOf(CleanItem item) => [
    ...item.rule.closeApps,
    if (item.rule.category == CleanCategory.appCaches) item.name,
  ];

  @override
  Future<DiskSpace> diskSpace() => _system.diskSpace();

  @override
  Future<void> openTrash() => _system.openTrash();

  /// Everything checked at scan time may have changed: check it again.
  Future<bool> _isStillSafe(CleanItem item) async {
    if (item.rule.risk == RiskLevel.red || !_guard.canRemove(item.path)) {
      return false;
    }
    if (!await _scanner.isUnlinked(item.path, _guard.home)) return false;
    final info = await _scanner.inspect(item.path);
    return !info.hasProtected && !info.unreadable;
  }
}
