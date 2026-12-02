import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/cleanup_repository.dart';

/// Shows the Trash, where the user empties it or restores items.
class OpenTrash implements UseCase<void, NoParams> {
  const OpenTrash(this._repository);

  final CleanupRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) async {
    try {
      await _repository.openTrash();
      return const Success(null);
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
