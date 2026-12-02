import 'package:equatable/equatable.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_file.dart';
import '../entities/app_report.dart';
import '../entities/installed_app.dart';
import '../repositories/apps_repository.dart';

final class RemoveAppFilesParams extends Equatable {
  const RemoveAppFilesParams(this.app, this.files);

  final InstalledApp app;
  final List<AppFile> files;

  @override
  List<Object?> get props => [app, files];
}

/// Uninstalls, or only clears caches, depending on the files chosen. Red files
/// are refused here too (RNF02).
class RemoveAppFiles implements UseCase<AppReport, RemoveAppFilesParams> {
  const RemoveAppFiles(this._repository);

  final AppsRepository _repository;

  @override
  Future<Result<AppReport>> call(RemoveAppFilesParams params) async {
    try {
      final report = await _repository.moveToTrash(params.app, [
        for (final f in params.files)
          if (f.isSelectable) f,
      ]);
      return Success(
        AppReport(
          moved: report.moved,
          skipped: [
            ...report.skipped,
            for (final f in params.files)
              if (!f.isSelectable) (f, SkipReason.blocked),
          ],
        ),
      );
    } on Object catch (error) {
      return ResultFailure(mapExceptionToFailure(error));
    }
  }
}
