import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/inventory_item.dart';
import '../entities/inventory_kind.dart';
import '../repositories/inventory_repository.dart';

final class SearchInventoryParams {
  const SearchInventoryParams(this.kind, this.cancellation);

  final InventoryKind kind;
  final SearchCancellation cancellation;
}

/// Items of a kind; duplicates stay together, everything else by size.
class SearchInventory
    implements UseCase<List<InventoryItem>, SearchInventoryParams> {
  const SearchInventory(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<List<InventoryItem>>> call(SearchInventoryParams params) async {
    try {
      final items = [
        ...await _repository.search(params.kind, params.cancellation),
      ];
      items.sort((a, b) {
        final bySize = b.sizeBytes.compareTo(a.sizeBytes);
        if (bySize != 0) return bySize;
        final byGroup = a.group.compareTo(b.group);
        return byGroup != 0 ? byGroup : a.path.compareTo(b.path);
      });
      return Success(items);
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
