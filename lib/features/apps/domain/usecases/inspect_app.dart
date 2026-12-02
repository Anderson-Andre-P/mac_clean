import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_details.dart';
import '../entities/installed_app.dart';
import '../repositories/apps_repository.dart';

class InspectApp implements UseCase<AppDetails, InstalledApp> {
  const InspectApp(this._repository);

  final AppsRepository _repository;

  @override
  Future<Result<AppDetails>> call(InstalledApp params) async {
    try {
      return Success(await _repository.inspect(params));
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
