import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/installed_app.dart';
import '../repositories/apps_repository.dart';

/// Installed apps, by name.
class ListApps implements UseCase<List<InstalledApp>, NoParams> {
  const ListApps(this._repository);

  final AppsRepository _repository;

  @override
  Future<Result<List<InstalledApp>>> call(NoParams params) async {
    try {
      final apps = [...await _repository.list()];
      return Success(
        apps..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        ),
      );
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
