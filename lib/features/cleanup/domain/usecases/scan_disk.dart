import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/clean_category.dart';
import '../entities/clean_item.dart';
import '../entities/scan_result.dart';
import '../repositories/cleanup_repository.dart';

final class ScanParams {
  const ScanParams({
    required this.categories,
    required this.cancellation,
    this.onItem,
  });

  final Set<CleanCategory> categories;
  final ScanCancellation cancellation;
  final void Function(CleanItem item)? onItem;
}

final class ScanDisk implements UseCase<ScanResult, ScanParams> {
  const ScanDisk(this._repository);

  final CleanupRepository _repository;

  @override
  Future<Result<ScanResult>> call(ScanParams params) async {
    try {
      return Success(
        await _repository.scan(
          categories: params.categories,
          cancellation: params.cancellation,
          onItem: params.onItem,
        ),
      );
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
