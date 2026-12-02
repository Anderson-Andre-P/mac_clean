import 'package:flutter_app_template/core/error/app_exception.dart';
import 'package:flutter_app_template/core/error/failure.dart';
import 'package:flutter_app_template/core/error/result.dart';
import 'package:flutter_app_template/core/usecase/usecase.dart';
import 'package:flutter_app_template/core/utils/risk_level.dart';
import 'package:flutter_app_template/features/apps/domain/entities/app_details.dart';
import 'package:flutter_app_template/features/apps/domain/entities/app_file.dart';
import 'package:flutter_app_template/features/apps/domain/entities/app_report.dart';
import 'package:flutter_app_template/features/apps/domain/entities/installed_app.dart';
import 'package:flutter_app_template/features/apps/domain/repositories/apps_repository.dart';
import 'package:flutter_app_template/features/apps/domain/usecases/inspect_app.dart';
import 'package:flutter_app_template/features/apps/domain/usecases/list_apps.dart';
import 'package:flutter_app_template/features/apps/domain/usecases/remove_app_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppsRepository extends Mock implements AppsRepository {}

InstalledApp _app(String name) => InstalledApp(
  path: '/Applications/$name.app',
  bundleId: 'x.$name',
  name: name,
  canUninstall: true,
);

void main() {
  late MockAppsRepository repository;
  final zoom = _app('Zoom');

  setUp(() => repository = MockAppsRepository());

  test('ListApps sorts by name, ignoring case', () async {
    final getman = _app('getman');
    when(() => repository.list()).thenAnswer((_) async => [zoom, getman]);
    final result = await ListApps(repository)(const NoParams());
    expect(result, Success([getman, zoom]));
  });

  test('RemoveAppFiles never hands a red file to the repository', () async {
    const red = AppFile(
      path: '/a',
      kind: AppFileKind.data,
      risk: RiskLevel.red,
      sizeBytes: 1,
    );
    when(() => repository.moveToTrash(zoom, []))
        .thenAnswer((_) async => const AppReport(moved: [], skipped: []));
    final result = await RemoveAppFiles(repository)(
      RemoveAppFilesParams(zoom, const [red]),
    );
    expect(
      result,
      const Success(AppReport(moved: [], skipped: [(red, SkipReason.blocked)])),
    );
  });

  test('every usecase returns a failure instead of throwing', () async {
    const error = StorageException('x');
    when(() => repository.list()).thenThrow(error);
    when(() => repository.inspect(zoom)).thenThrow(error);
    when(() => repository.moveToTrash(zoom, any())).thenThrow(error);
    expect(
      await ListApps(repository)(const NoParams()),
      const ResultFailure<List<InstalledApp>>(StorageFailure()),
    );
    expect(
      await InspectApp(repository)(zoom),
      const ResultFailure<AppDetails>(StorageFailure()),
    );
    expect(
      await RemoveAppFiles(repository)(RemoveAppFilesParams(zoom, const [])),
      const ResultFailure<AppReport>(StorageFailure()),
    );
  });
}
