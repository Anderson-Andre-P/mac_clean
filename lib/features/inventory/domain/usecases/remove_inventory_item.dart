import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/skip_reason.dart';
import '../entities/inventory_item.dart';
import '../repositories/inventory_repository.dart';

/// Moves one item to the Trash; the value is why it stayed, or `null`.
class RemoveInventoryItem implements UseCase<SkipReason?, InventoryItem> {
  const RemoveInventoryItem(this._repository);

  final InventoryRepository _repository;

  @override
  Future<Result<SkipReason?>> call(InventoryItem params) async {
    if (!params.isRemovable) return const Success(SkipReason.blocked);
    try {
      return Success(await _repository.moveToTrash(params));
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
