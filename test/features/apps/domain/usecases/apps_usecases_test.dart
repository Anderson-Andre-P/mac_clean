import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/core/usecase/usecase.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/apps/domain/entities/app_details.dart';
import 'package:mac_clean/features/apps/domain/entities/app_file.dart';
import 'package:mac_clean/features/apps/domain/entities/app_report.dart';
import 'package:mac_clean/features/apps/domain/entities/installed_app.dart';
import 'package:mac_clean/features/apps/domain/repositories/apps_repository.dart';
import 'package:mac_clean/features/apps/domain/usecases/inspect_app.dart';
import 'package:mac_clean/features/apps/domain/usecases/list_apps.dart';
import 'package:mac_clean/features/apps/domain/usecases/remove_app_files.dart';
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
