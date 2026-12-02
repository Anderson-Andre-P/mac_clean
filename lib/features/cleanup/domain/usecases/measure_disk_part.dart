import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/disk_part.dart';
import '../repositories/disk_usage_repository.dart';

class MeasureDiskPart implements UseCase<int, DiskPart> {
  const MeasureDiskPart(this._repository);

  final DiskUsageRepository _repository;

  @override
  Future<Result<int>> call(DiskPart params) async {
    try {
      return Success(await _repository.measure(params));
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
