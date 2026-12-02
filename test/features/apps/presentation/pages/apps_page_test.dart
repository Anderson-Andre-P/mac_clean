import 'package:bloc_test/bloc_test.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/apps/application/apps_bloc.dart';
import 'package:mac_clean/features/apps/domain/entities/app_details.dart';
import 'package:mac_clean/features/apps/domain/entities/app_file.dart';
import 'package:mac_clean/features/apps/domain/entities/app_report.dart';
import 'package:mac_clean/features/apps/domain/entities/installed_app.dart';
import 'package:mac_clean/features/apps/presentation/apps_keys.dart';
import 'package:mac_clean/features/apps/presentation/apps_strings.dart';
import 'package:mac_clean/features/apps/presentation/pages/apps_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockAppsBloc extends MockBloc<AppsEvent, AppsState> implements AppsBloc {}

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
  sizeBytes: 200000000,
);
const _cache = AppFile(
  path: '/Users/ana/Library/Caches/us.zoom.xos',
  kind: AppFileKind.cache,
  risk: RiskLevel.green,
  sizeBytes: 100000000,
);
const _red = AppFile(
  path: '/Users/ana/Library/Application Support/us.zoom.xos',
  kind: AppFileKind.data,
  risk: RiskLevel.red,
  sizeBytes: 5,
);

void main() {
  late MockAppsBloc bloc;
  final ready = AppsState(
    status: AppsStatus.ready,
    apps: const [_zoom, _mail],
    details: {
      _zoom.path: const AppDetails([_bundle, _cache, _red]),
    },
  );
  final opened = ready.copyWith(
    opened: () => _zoom,
    selected: {_bundle.path, _cache.path},
  );

  setUpAll(() => registerFallbackValue(const AppsStarted()));
  setUp(() => bloc = MockAppsBloc());

  Future<void> pump(
    WidgetTester tester,
    AppsState state, {
    bool dark = false,
    List<AppsState> next = const [],
    Size size = const Size(1180, 760),
    double textScale = 1,
  }) async {
    useDesktopScreen(tester, size);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    whenListen(bloc, Stream.fromIterable(next), initialState: state);
    await pumpApp(
      tester,
      BlocProvider<AppsBloc>.value(value: bloc, child: const AppsPage()),
      dark: dark,
    );
    await tester.pump();
  }

  group('every view, with larger text,', () {
    for (final size in windowSizes) {
      testBothThemes('fits ${size.width.toInt()}x${size.height.toInt()}', (
        t,
        dark,
      ) async {
        for (final state in [
          ready,
          opened,
          const AppsState(status: AppsStatus.ready),
        ]) {
          await pump(t, state, dark: dark, size: size, textScale: 1.5);
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
        }
      });
    }
  });

  testBothThemes('lists apps with their size', (t, dark) async {
    await pump(t, ready, dark: dark);
    expect(find.text('Zoom'), findsOneWidget);
    expect(find.text('300 MB'), findsOneWidget);
    expect(find.text(AppsStrings.measuring), findsOneWidget);
    expect(find.text(AppsStrings.system), findsOneWidget);
  });

  testWidgets('clears the cache beside uninstalling', (t) async {
    await pump(t, ready);
    await t.tap(find.byKey(AppsKeys.clearCache(_zoom)));
    verify(() => bloc.add(const AppsCacheCleared(_zoom))).called(1);
    await t.tap(find.byKey(AppsKeys.uninstall(_zoom)));
    verify(() => bloc.add(const AppsUninstallOpened(_zoom))).called(1);
  });

  testWidgets('a system app cannot be uninstalled', (t) async {
    await pump(t, ready);
    await t.tap(find.byKey(AppsKeys.uninstall(_mail)));
    verifyNever(() => bloc.add(any()));
  });

  testBothThemes('uninstall shows every file before moving', (t, dark) async {
    await pump(t, opened, dark: dark);
    expect(find.text(_cache.path), findsOneWidget);
    expect(find.text('Bloqueado'), findsOneWidget);
    expect(find.text(AppsStrings.selection(2, '300 MB')), findsOneWidget);
    await t.tap(find.byKey(AppsKeys.file(_red)));
    verifyNever(() => bloc.add(any()));
    await t.tap(find.byKey(AppsKeys.file(_cache)));
    verify(() => bloc.add(const AppsFileToggled(_cache))).called(1);
  });

  testWidgets('nothing moves before confirming', (t) async {
    await pump(t, opened);
    await t.tap(find.byKey(AppsKeys.move));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.confirmTitle('Zoom')), findsOneWidget);
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    verifyNever(() => bloc.add(any()));
    await t.tap(find.byKey(AppsKeys.move));
    await t.pumpAndSettle();
    await t.tap(find.text(AppsStrings.move).last);
    await t.pumpAndSettle();
    verify(() => bloc.add(const AppsUninstallConfirmed())).called(1);
  });

  testWidgets('says why an open app was left alone', (t) async {
    await pump(
      t,
      ready,
      next: [
        ready.copyWith(
          notice: const AppsNotice(
            1,
            report: AppReport(
              moved: [],
              skipped: [(_cache, SkipReason.appOpen)],
            ),
          ),
        ),
      ],
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(AppsStrings.movedNothing), findsOneWidget);
    expect(
      find.text(AppsStrings.skipped(1, SkipReason.appOpen)),
      findsOneWidget,
    );
    await t.pumpAndSettle(const Duration(seconds: 5));
  });

  testBothThemes('a failure offers a retry', (t, dark) async {
    await pump(
      t,
      const AppsState(status: AppsStatus.failure, failure: StorageFailure()),
      dark: dark,
    );
    await t.tap(find.text(AppsStrings.reload));
    verify(() => bloc.add(const AppsStarted())).called(1);
  });

  test('last use reads naturally', () {
    final now = DateTime(2026, 12, 2, 1);
    for (final (date, text) in [
      (null, 'Último uso desconhecido'),
      (now, 'Usado hoje'),
      (DateTime(2026, 12, 1, 23), 'Usado ontem'),
      (DateTime(2026, 11, 20), 'Usado há 12 dias'),
      (DateTime(2026, 10, 25), 'Usado há 1 mês'),
      (DateTime(2026, 5, 2), 'Usado há 7 meses'),
      (DateTime(2024, 5, 2), 'Usado há 2 anos'),
    ]) {
      expect(AppsStrings.lastUsed(date, now), text);
    }
  });

  testWidgets('typing searches and no match says so', (t) async {
    await pump(t, ready.copyWith(query: 'xyz'));
    expect(find.text(AppsStrings.noMatch), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'zo');
    verify(() => bloc.add(const AppsQueryChanged('zo'))).called(1);
  });
}
