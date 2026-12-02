import 'package:bloc_test/bloc_test.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/features/cleanup/application/cleanup_bloc.dart';
import 'package:mac_clean/features/cleanup/application/disk_usage_bloc.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_category.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_item.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_report.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_rule.dart';
import 'package:mac_clean/features/cleanup/domain/entities/disk_part.dart';
import 'package:mac_clean/features/cleanup/domain/entities/disk_space.dart';
import 'package:mac_clean/core/widgets/app_segmented_bar.dart';
import 'package:mac_clean/core/widgets/dialogs/app_progress_dialog.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/cleanup/presentation/cleanup_keys.dart';
import 'package:mac_clean/features/cleanup/presentation/cleanup_strings.dart';
import 'package:mac_clean/features/cleanup/presentation/pages/cleanup_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockCleanupBloc extends MockBloc<CleanupEvent, CleanupState>
    implements CleanupBloc {}

class MockDiskUsageBloc extends MockBloc<DiskUsageEvent, DiskUsageState>
    implements DiskUsageBloc {}

CleanItem _item(String name, CleanCategory category) => CleanItem(
  path: '/Users/ana/Library/Caches/$name',
  sizeBytes: 2000000000,
  rule: CleanRule(
    id: name,
    category: category,
    risk: RiskLevel.green,
    reasons: const {'pt': 'Recriado pelo app.'},
    paths: const [],
  ),
);

void main() {
  final app = _item('com.app', CleanCategory.appCaches);
  final log = _item('app-log', CleanCategory.logs);
  final review = CleanupState(
    status: CleanupStatus.review,
    items: [app, log],
    selected: {app.path, log.path},
    unreadable: const ['/Users/ana/Library/Caches/x'],
  );
  late MockCleanupBloc bloc;
  late MockDiskUsageBloc usage;

  setUpAll(() => registerFallbackValue(const CleanupStarted()));
  setUp(() {
    bloc = MockCleanupBloc();
    usage = MockDiskUsageBloc();
    whenListen(
      usage,
      const Stream<DiskUsageState>.empty(),
      initialState: const DiskUsageState(
        measuring: true,
        parts: {DiskPart.apps: 50000000000, DiskPart.documents: 100000000000},
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester,
    CleanupState state, {
    bool dark = false,
    Size size = const Size(1180, 760),
    double textScale = 1,
  }) async {
    useDesktopScreen(tester, size);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    whenListen(bloc, const Stream<CleanupState>.empty(), initialState: state);
    await pumpApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<CleanupBloc>.value(value: bloc),
          BlocProvider<DiskUsageBloc>.value(value: usage),
        ],
        child: const CleanupPage(),
      ),
      dark: dark,
    );
    await tester.pump();
  }

  group('every view, with larger text,', () {
    final states = [
      const CleanupState(
        disk: DiskSpace(totalBytes: 494000000000, freeBytes: 94000000000),
      ),
      CleanupState(status: CleanupStatus.scanning, items: [app]),
      review,
      const CleanupState(status: CleanupStatus.review),
      CleanupState(
        status: CleanupStatus.done,
        items: [log],
        report: CleanReport(
          moved: [app],
          skipped: [SkippedItem(log, SkipReason.appOpen)],
        ),
      ),
    ];
    for (final size in windowSizes) {
      testBothThemes('fits ${size.width.toInt()}x${size.height.toInt()}', (
        t,
        dark,
      ) async {
        for (final state in states) {
          await pump(t, state, dark: dark, size: size, textScale: 1.5);
          final expand = find.byKey(
            CleanupKeys.expand(CleanCategory.appCaches),
          );
          if (expand.evaluate().isNotEmpty) {
            await t.ensureVisible(expand);
            await t.tap(expand);
            await t.pump();
          }
          expect(t.takeException(), isNull, reason: '${state.status}');
          await t.pumpWidget(const SizedBox());
        }
      });
    }
  });

  testBothThemes('home shows the disk and starts a scan', (t, dark) async {
    await pump(
      t,
      const CleanupState(
        disk: DiskSpace(totalBytes: 494000000000, freeBytes: 94000000000),
      ),
      dark: dark,
    );
    expect(find.text('400 GB usados de 494 GB'), findsOneWidget);
    await t.tap(find.byKey(CleanupKeys.scan));
    verify(() => bloc.add(const CleanupScanRequested())).called(1);
  });

  testWidgets('categories can be turned off', (t) async {
    await pump(t, const CleanupState(disabled: {CleanCategory.logs}));
    await t.tap(find.byKey(CleanupKeys.enable(CleanCategory.logs)));
    verify(
      () => bloc.add(
        const CleanupCategoryEnabled(CleanCategory.logs, enabled: true),
      ),
    ).called(1);
  });

  testBothThemes('splits the disk by part', (t, dark) async {
    await pump(
      t,
      const CleanupState(
        disk: DiskSpace(totalBytes: 500000000000, freeBytes: 100000000000),
      ),
      dark: dark,
    );
    double width(String label) =>
        t.getSize(find.byKey(AppSegmentedBar.segmentKey(label))).width;
    final apps = width(CleanupStrings.diskPart(DiskPart.apps));
    expect(
      width(CleanupStrings.diskPart(DiskPart.documents)),
      closeTo(apps * 2, 1),
    );
    expect(width(CleanupStrings.diskMeasuringRest), closeTo(apps * 5, 1));
    expect(find.text(CleanupStrings.measuring), findsNWidgets(3));
    expect(find.text('100 GB'), findsNWidgets(2));
  });

  testBothThemes('scanning can be cancelled', (t, dark) async {
    await pump(
      t,
      CleanupState(status: CleanupStatus.scanning, items: [app]),
      dark: dark,
    );
    expect(find.byKey(AppProgressDialog.dialogKey), findsOneWidget);
    expect(find.text(CleanupStrings.foundSoFar('2 GB')), findsOneWidget);
    await t.tap(find.byKey(CleanupKeys.cancel));
    verify(() => bloc.add(const CleanupScanCancelled())).called(1);
  });

  testBothThemes('review lists categories and unreadable places', (
    t,
    dark,
  ) async {
    await pump(t, review, dark: dark);
    expect(find.text('Caches de apps'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text(CleanupStrings.unreadable(1)), findsOneWidget);
    expect(find.text(CleanupStrings.selection(2, '4 GB')), findsOneWidget);
  });

  testWidgets('nothing is cleaned before confirming', (t) async {
    await pump(t, review);
    await t.tap(find.byKey(CleanupKeys.cleanSelected));
    await t.pumpAndSettle();
    expect(find.text(CleanupStrings.confirmTitle('4 GB')), findsOneWidget);
    verifyNever(() => bloc.add(any()));
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('confirming cleans the selected items', (t) async {
    await pump(t, review);
    await t.tap(find.byKey(CleanupKeys.cleanSelected));
    await t.pumpAndSettle();
    await t.tap(find.text(CleanupStrings.confirm));
    await t.pumpAndSettle();
    verify(() => bloc.add(CleanupCleanConfirmed([app, log]))).called(1);
  });

  testWidgets('"all caches" leaves the logs', (t) async {
    await pump(t, review);
    await t.tap(find.byKey(CleanupKeys.cleanAll));
    await t.pumpAndSettle();
    expect(
      find.text(CleanupStrings.confirmAllTitle(CleanupScope.mac)),
      findsOneWidget,
    );
    await t.tap(find.text(CleanupStrings.confirm));
    await t.pumpAndSettle();
    verify(() => bloc.add(CleanupCleanConfirmed([app]))).called(1);
  });

  testWidgets('a category without safe items has nothing to clean', (t) async {
    const amber = CleanItem(
      path: '/Users/ana/.gradle/wrapper/dists/gradle-8',
      sizeBytes: 1,
      rule: CleanRule(
        id: 'w',
        category: CleanCategory.devCaches,
        risk: RiskLevel.amber,
        reasons: {},
        paths: [],
      ),
    );
    await pump(
      t,
      const CleanupState(
        scope: CleanupScope.dev,
        status: CleanupStatus.review,
        items: [amber],
      ),
    );
    await t.tap(find.byKey(CleanupKeys.cleanCategory(CleanCategory.devCaches)));
    await t.pumpAndSettle();
    expect(find.text(CleanupStrings.confirm), findsNothing);
    expect(find.text('Limpar todos os caches Dev'), findsOneWidget);
  });

  testWidgets('an expanded category cleans one item', (t) async {
    await pump(t, review);
    expect(find.text('com.app'), findsNothing);
    await t.tap(find.byKey(CleanupKeys.expand(CleanCategory.appCaches)));
    await t.pumpAndSettle();
    expect(find.text('Recriado pelo app.'), findsOneWidget);
    await t.tap(find.byKey(CleanupKeys.cleanItem(app)));
    await t.pumpAndSettle();
    await t.tap(find.text(CleanupStrings.confirm));
    await t.pumpAndSettle();
    verify(() => bloc.add(CleanupCleanConfirmed([app]))).called(1);
  });

  testWidgets('checkboxes toggle a category and an item', (t) async {
    await pump(t, review);
    await t.tap(find.byKey(CleanupKeys.check(CleanCategory.logs)));
    verify(() => bloc.add(const CleanupCategoryToggled(CleanCategory.logs)))
        .called(1);
    await t.tap(find.byKey(CleanupKeys.expand(CleanCategory.appCaches)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(CleanupKeys.checkItem(app)));
    verify(() => bloc.add(CleanupItemToggled(app))).called(1);
  });

  testWidgets('with nothing selected the clean button is off', (t) async {
    await pump(t, CleanupState(status: CleanupStatus.review, items: [log]));
    await t.tap(find.byKey(CleanupKeys.cleanSelected));
    await t.tap(find.byKey(CleanupKeys.cleanAll));
    await t.pumpAndSettle();
    expect(find.text(CleanupStrings.confirm), findsNothing);
  });

  testBothThemes('an empty review says so', (t, dark) async {
    await pump(t, const CleanupState(status: CleanupStatus.review), dark: dark);
    expect(find.text(CleanupStrings.emptyTitle), findsOneWidget);
  });

  testBothThemes('result shows what moved and what stayed', (t, dark) async {
    await pump(
      t,
      CleanupState(
        status: CleanupStatus.done,
        items: [log],
        report: CleanReport(
          moved: [app],
          skipped: [SkippedItem(log, SkipReason.appOpen)],
        ),
      ),
      dark: dark,
    );
    expect(find.text(CleanupStrings.moved('2 GB')), findsOneWidget);
    expect(find.text(CleanupStrings.trashNote), findsOneWidget);
    expect(
      find.text(CleanupStrings.skipReason(SkipReason.appOpen)),
      findsOneWidget,
    );
    await t.tap(find.text(CleanupStrings.openTrash));
    verify(() => bloc.add(const CleanupTrashOpened())).called(1);
    await t.tap(find.text(CleanupStrings.backToReview));
    verify(() => bloc.add(const CleanupReviewReopened())).called(1);
  });

  testWidgets('a result with nothing moved does not claim success', (t) async {
    await pump(
      t,
      CleanupState(
        status: CleanupStatus.done,
        report: CleanReport(
          moved: const [],
          skipped: [SkippedItem(log, SkipReason.failed)],
        ),
      ),
    );
    expect(find.text(CleanupStrings.movedNothing), findsOneWidget);
    expect(find.text(CleanupStrings.openTrash), findsNothing);
  });

  testBothThemes('a failure offers a retry', (t, dark) async {
    await pump(
      t,
      const CleanupState(
        status: CleanupStatus.failure,
        failure: StorageFailure(),
      ),
      dark: dark,
    );
    await t.tap(find.text(CleanupStrings.retry));
    verify(() => bloc.add(const CleanupScanRequested())).called(1);
  });
}
