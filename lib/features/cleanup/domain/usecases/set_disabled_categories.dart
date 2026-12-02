import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/clean_category.dart';
import '../repositories/scan_preferences.dart';

class SetDisabledCategories implements UseCase<void, Set<CleanCategory>> {
  const SetDisabledCategories(this._preferences);

  final ScanPreferences _preferences;

  @override
  Future<Result<void>> call(Set<CleanCategory> params) async {
    try {
      await _preferences.setDisabled(params);
      return const Success(null);
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
