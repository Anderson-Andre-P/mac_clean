import '../entities/clean_category.dart';
import '../entities/clean_item.dart';
import '../entities/clean_report.dart';
import '../entities/disk_space.dart';
import '../entities/scan_result.dart';

/// Lets the caller stop a running scan.
final class ScanCancellation {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

abstract interface class CleanupRepository {
  /// Finds removable data in [categories]. Never changes the disk.
  Future<ScanResult> scan({
    required Set<CleanCategory> categories,
    required ScanCancellation cancellation,
    void Function(CleanItem item)? onItem,
  });

  /// Moves [items] to the Trash one by one; a failure does not stop the rest.
  Future<CleanReport> moveToTrash(List<CleanItem> items);

  /// Capacity of the startup disk.
  Future<DiskSpace> diskSpace();

  /// Shows the Trash in Finder.
  Future<void> openTrash();
}
