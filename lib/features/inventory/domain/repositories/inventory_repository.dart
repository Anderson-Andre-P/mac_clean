import '../../../../core/utils/skip_reason.dart';
import '../entities/inventory_item.dart';
import '../entities/inventory_kind.dart';

/// Lets the caller stop a running search.
final class SearchCancellation {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

abstract interface class InventoryRepository {
  /// Finds items of [kind]. Never changes the disk.
  Future<List<InventoryItem>> search(
    InventoryKind kind,
    SearchCancellation cancellation,
  );

  /// Removes one item; `null` means it was removed. It goes to the Trash,
  /// except an item that says it [InventoryItem.isPermanent].
  Future<SkipReason?> remove(InventoryItem item);
}
