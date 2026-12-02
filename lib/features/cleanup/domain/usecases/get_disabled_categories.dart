import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/clean_category.dart';
import '../repositories/scan_preferences.dart';

class GetDisabledCategories implements UseCase<Set<CleanCategory>, NoParams> {
  const GetDisabledCategories(this._preferences);

  final ScanPreferences _preferences;

  @override
  Future<Result<Set<CleanCategory>>> call(NoParams params) async {
    try {
      return Success(_preferences.disabled);
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
