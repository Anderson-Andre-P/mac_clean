import 'package:bloc_test/bloc_test.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/core/usecase/usecase.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/apps/application/apps_bloc.dart';
import 'package:mac_clean/features/apps/domain/entities/app_details.dart';
import 'package:mac_clean/features/apps/domain/entities/app_file.dart';
import 'package:mac_clean/features/apps/domain/entities/app_report.dart';
import 'package:mac_clean/features/apps/domain/entities/installed_app.dart';
import 'package:mac_clean/features/apps/domain/usecases/inspect_app.dart';
import 'package:mac_clean/features/apps/domain/usecases/list_apps.dart';
import 'package:mac_clean/features/apps/domain/usecases/remove_app_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockListApps extends Mock implements ListApps {}

class MockInspectApp extends Mock implements InspectApp {}

class MockRemoveAppFiles extends Mock implements RemoveAppFiles {}

const _zoom = InstalledApp(
  path: '/Applications/Zoom.app',
  bundleId: 'us.zoom.xos',
  name: 'Zoom',
  canUninstall: true,
);
const _mail = InstalledApp(
  path: '/Applications/Mail.app',
  bundleId: 'com.apple.mail',
  name: 'Mail',
  canUninstall: false,
);
const _bundle = AppFile(
  path: '/Applications/Zoom.app',
  kind: AppFileKind.app,
  risk: RiskLevel.amber,
  sizeBytes: 100,
);
const _cache = AppFile(
  path: '/cache',
  kind: AppFileKind.cache,
  risk: RiskLevel.green,
  sizeBytes: 10,
);
const _data = AppFile(
  path: '/data',
  kind: AppFileKind.data,
  risk: RiskLevel.amber,
  sizeBytes: 5,
);
const _red = AppFile(
  path: '/red',
  kind: AppFileKind.data,
  risk: RiskLevel.red,
  sizeBytes: 5,
);
const _details = AppDetails([_bundle, _cache, _data, _red]);

void main() {
  late MockListApps listApps;
  late MockInspectApp inspect;
  late MockRemoveAppFiles remove;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(_zoom);
    registerFallbackValue(const RemoveAppFilesParams(_zoom, []));
  });

  setUp(() {
    listApps = MockListApps();
    inspect = MockInspectApp();
    remove = MockRemoveAppFiles();
    when(() => inspect(any())).thenAnswer((_) async => const Success(_details));
  });

  AppsBloc build() =>
      AppsBloc(listApps: listApps, inspectApp: inspect, removeFiles: remove);

  final ready = AppsState(
    status: AppsStatus.ready,
    apps: const [_zoom, _mail],
    details: {_zoom.path: _details, _mail.path: _details},
  );
  final opened = ready.copyWith(
    opened: () => _zoom,
    selected: {_bundle.path, _cache.path},
  );

  group('started', () {
    blocTest<AppsBloc, AppsState>(
      'lists first, then measures each app',
      setUp: () =>
          when(() => listApps(any()))
              .thenAnswer((_) async => const Success([_zoom])),
      build: build,
      act: (b) => b.add(const AppsStarted()),
      expect: () => [
        const AppsState(),
        const AppsState(status: AppsStatus.ready, apps: [_zoom]),
        AppsState(
          status: AppsStatus.ready,
          apps: const [_zoom],
          details: {_zoom.path: _details},
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      'shows a failure',
      setUp: () =>
          when(() => listApps(any()))
              .thenAnswer((_) async => const ResultFailure(StorageFailure())),
      build: build,
      act: (b) => b.add(const AppsStarted()),
      expect: () => const [
        AppsState(),
        AppsState(status: AppsStatus.failure, failure: StorageFailure()),
      ],
    );
  });

  group('cache', () {
    blocTest<AppsBloc, AppsState>(
      'moves only the caches and measures the app again',
      setUp: () {
        when(() => remove(any())).thenAnswer(
          (_) async => const Success(AppReport(moved: [_cache], skipped: [])),
        );
        when(() => inspect(any()))
            .thenAnswer((_) async => const Success(AppDetails([_bundle])));
      },
      build: build,
      seed: () => ready,
      act: (b) => b.add(const AppsCacheCleared(_zoom)),
      verify: (b) {
        verify(() => remove(const RemoveAppFilesParams(_zoom, [_cache])))
            .called(1);
        expect(b.state.apps, contains(_zoom));
        expect(b.state.detailsOf(_zoom), const AppDetails([_bundle]));
        expect(b.state.removing, isFalse);
        expect(b.state.notice?.report?.moved, [_cache]);
      },
    );

    blocTest<AppsBloc, AppsState>(
      'two equal outcomes are two notices',
      setUp: () => when(() => remove(any())).thenAnswer(
        (_) async => const Success(
          AppReport(moved: [], skipped: [(_cache, SkipReason.appOpen)]),
        ),
      ),
      build: build,
      seed: () => ready,
      act: (b) async {
        b.add(const AppsCacheCleared(_zoom));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const AppsCacheCleared(_zoom));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) => expect(b.state.notice?.id, 2),
    );
  });

  group('uninstall', () {
    blocTest<AppsBloc, AppsState>(
      'opens with the app and safe leftovers selected',
      build: build,
      seed: () => ready,
      act: (b) => b.add(const AppsUninstallOpened(_zoom)),
      expect: () => [opened],
    );

    blocTest<AppsBloc, AppsState>(
      'never opens for a system app',
      build: build,
      seed: () => ready,
      act: (b) => b.add(const AppsUninstallOpened(_mail)),
      expect: () => isEmpty,
    );

    blocTest<AppsBloc, AppsState>(
      'toggles a file, except a red one',
      build: build,
      seed: () => opened,
      act: (b) => b
        ..add(const AppsFileToggled(_red))
        ..add(const AppsFileToggled(_data)),
      expect: () => [
        opened.copyWith(selected: {_bundle.path, _cache.path, _data.path}),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      'confirming moves the selected files and drops the app',
      setUp: () => when(() => remove(any())).thenAnswer(
        (_) async =>
            const Success(AppReport(moved: [_bundle, _cache], skipped: [])),
      ),
      build: build,
      seed: () => opened,
      act: (b) => b.add(const AppsUninstallConfirmed()),
      verify: (b) {
        verify(
          () => remove(const RemoveAppFilesParams(_zoom, [_bundle, _cache])),
        ).called(1);
        expect(b.state.apps, [_mail]);
        expect(b.state.opened, isNull);
        expect(b.state.selected, isEmpty);
      },
    );

    blocTest<AppsBloc, AppsState>(
      'stays open when the app could not be moved',
      setUp: () => when(() => remove(any())).thenAnswer(
        (_) async => const Success(
          AppReport(moved: [], skipped: [(_bundle, SkipReason.failed)]),
        ),
      ),
      build: build,
      seed: () => opened,
      act: (b) => b.add(const AppsUninstallConfirmed()),
      verify: (b) {
        expect(b.state.opened, _zoom);
        expect(b.state.apps, contains(_zoom));
        expect(b.state.removing, isFalse);
      },
    );

    blocTest<AppsBloc, AppsState>(
      'a failure is a notice and unlocks the screen',
      setUp: () =>
          when(() => remove(any()))
              .thenAnswer((_) async => const ResultFailure(StorageFailure())),
      build: build,
      seed: () => opened,
      act: (b) => b.add(const AppsUninstallConfirmed()),
      expect: () => [
        opened.copyWith(removing: true),
        opened.copyWith(notice: const AppsNotice(1, failure: StorageFailure())),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      'closing clears the selection',
      build: build,
      seed: () => opened,
      act: (b) => b.add(const AppsUninstallClosed()),
      expect: () => [ready],
    );
  });

  blocTest<AppsBloc, AppsState>(
    'the query filters by name, ignoring case',
    build: build,
    seed: () => ready,
    act: (b) => b.add(const AppsQueryChanged(' ZOO')),
    verify: (b) => expect(b.state.visibleApps, [_zoom]),
  );
}
