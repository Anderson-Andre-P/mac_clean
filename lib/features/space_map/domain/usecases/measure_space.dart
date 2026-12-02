import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/space_entry.dart';
import '../repositories/space_repository.dart';

final class MeasureSpaceParams {
  const MeasureSpaceParams(this.entry, this.shouldStop);

  final SpaceEntry entry;
  final bool Function() shouldStop;
}

class MeasureSpace implements UseCase<SpaceEntry, MeasureSpaceParams> {
  const MeasureSpace(this._repository);

  final SpaceRepository _repository;

  @override
  Future<Result<SpaceEntry>> call(MeasureSpaceParams params) async {
    try {
      return Success(
        await _repository.measure(params.entry, params.shouldStop),
      );
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
