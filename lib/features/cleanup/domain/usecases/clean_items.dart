import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/clean_item.dart';
import '../entities/clean_report.dart';
import '../repositories/cleanup_repository.dart';

/// Moves the chosen items to the Trash. Red items are refused here too, so no
/// screen can remove them by mistake (RNF02).
final class CleanItems implements UseCase<CleanReport, List<CleanItem>> {
  const CleanItems(this._repository);

  final CleanupRepository _repository;

  @override
  Future<Result<CleanReport>> call(List<CleanItem> params) async {
    try {
      final report = await _repository.moveToTrash([
        for (final item in params)
          if (item.isSelectable) item,
      ]);
      return Success(
        CleanReport(
          moved: report.moved,
          skipped: [
            ...report.skipped,
            for (final item in params)
              if (!item.isSelectable) SkippedItem(item, SkipReason.blocked),
          ],
        ),
      );
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
