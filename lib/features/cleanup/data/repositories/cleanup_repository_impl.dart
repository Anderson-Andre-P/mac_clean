import '../../domain/entities/clean_category.dart';
import '../../domain/entities/clean_item.dart';
import '../../domain/entities/clean_report.dart';
import '../../domain/entities/clean_rule.dart';
import '../../domain/entities/disk_space.dart';
import '../../../../core/utils/risk_level.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/cleanup_repository.dart';
import '../../../../core/utils/path_guard.dart';
import '../../../../core/system/disk_scanner.dart';
import '../../../../core/system/safe_trash.dart';
import '../../../../core/system/system_gateway.dart';

final class CleanupRepositoryImpl implements CleanupRepository {
  const CleanupRepositoryImpl({
    required this._loadRules,
    required this._guard,
    required this._scanner,
    required this._system,
    required this._trash,
  });

  final Future<List<CleanRule>> Function() _loadRules;
  final PathGuard _guard;
  final DiskScanner _scanner;
  final SystemGateway _system;
  final SafeTrash _trash;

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
      final reason = item.rule.risk == RiskLevel.red
          ? SkipReason.blocked
          : await _trash.move(
              item.path,
              owners: _ownersOf(item),
              processes: item.rule.closeProcesses,
            );
      if (reason == null) {
        moved.add(item);
      } else {
        skipped.add(SkippedItem(item, reason));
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
  Future<DiskSpace> diskSpace() async {
    final (:total, :free) = await _system.diskSpace();
    return DiskSpace(totalBytes: total, freeBytes: free);
  }

  @override
  Future<void> openTrash() => _system.openTrash();
}
