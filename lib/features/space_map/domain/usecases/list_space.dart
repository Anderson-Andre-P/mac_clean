import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/space_entry.dart';
import '../repositories/space_repository.dart';

/// Entries of a folder; `null` means the user's own folder.
class ListSpace implements UseCase<(String, List<SpaceEntry>), String?> {
  const ListSpace(this._repository);

  final SpaceRepository _repository;

  @override
  Future<Result<(String, List<SpaceEntry>)>> call(String? params) async {
    try {
      final folder = params ?? _repository.root;
      return Success((folder, await _repository.list(folder)));
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
