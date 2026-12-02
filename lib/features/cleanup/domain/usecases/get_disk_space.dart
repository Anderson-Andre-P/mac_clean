import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/disk_space.dart';
import '../repositories/cleanup_repository.dart';

/// Reads the capacity of the startup disk.
class GetDiskSpace implements UseCase<DiskSpace, NoParams> {
  const GetDiskSpace(this._repository);

  final CleanupRepository _repository;

  @override
  Future<Result<DiskSpace>> call(NoParams params) async {
    try {
      return Success(await _repository.diskSpace());
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
