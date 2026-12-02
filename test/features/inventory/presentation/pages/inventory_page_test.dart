import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/folders/folder_list.dart';
import 'package:mac_clean/core/folders/folders_bloc.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';
import 'package:mac_clean/core/widgets/app_button.dart';
import 'package:mac_clean/core/finder/finder_bloc.dart';
import 'package:mac_clean/core/finder/reveal_button.dart';
import 'package:mac_clean/features/inventory/application/inventory_bloc.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_kind.dart';
import 'package:mac_clean/features/inventory/presentation/inventory_keys.dart';
import 'package:mac_clean/features/inventory/presentation/inventory_strings.dart';
import 'package:mac_clean/features/inventory/presentation/pages/inventory_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockInventoryBloc extends MockBloc<InventoryEvent, InventoryState>
    implements InventoryBloc {}

class MockFoldersBloc extends MockBloc<FoldersEvent, FoldersState>
    implements FoldersBloc {}

InventoryItem _item(String path, RiskLevel risk) => InventoryItem(
  paths: [path],
  type: InventoryType.build,
  group: 'app',
  sizeBytes: 1200000000,
  risk: risk,
  modified: DateTime(2026, 3, 4),
);

class MockFinderBloc extends MockBloc<FinderEvent, int> implements FinderBloc {}

void main() {
  final green = _item('/Users/ana/Projects/app/build', RiskLevel.green);
  final red = _item('/Users/ana/Projects/other/build', RiskLevel.red);
  late MockInventoryBloc bloc;
  late MockFoldersBloc folders;
  late MockFinderBloc finder;

  setUpAll(() => registerFallbackValue(const InventorySearchRequested()));
  setUp(() {
    bloc = MockInventoryBloc();
    folders = MockFoldersBloc();
    finder = MockFinderBloc();
  });

  Future<void> pump(
    WidgetTester t,
    InventoryState state, {
    List<InventoryState> next = const [],
    List<String> projects = const ['/Users/ana/Projects'],
    Size size = const Size(1180, 760),
    double textScale = 1,
    bool dark = false,
  }) async {
    useDesktopScreen(t, size);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    whenListen(bloc, Stream.fromIterable(next), initialState: state);
    whenListen(
      folders,
      const Stream<FoldersState>.empty(),
      initialState: FoldersState(projects: projects),
    );
    await pumpApp(
      t,
      MultiBlocProvider(
        providers: [
          BlocProvider<InventoryBloc>.value(value: bloc),
          BlocProvider<FoldersBloc>.value(value: folders),
          BlocProvider<FinderBloc>.value(value: finder),
        ],
        child: const InventoryPage(),
      ),
      dark: dark,
    );
    await t.pump();
  }

  InventoryState state(InventoryStatus status) => InventoryState(
    kind: InventoryKind.projects,
    status: status,
    items: status == InventoryStatus.ready ? [green, red] : const [],
  );

  for (final size in windowSizes) {
    testBothThemes('fits $size with larger text', (t, dark) async {
      for (final status in InventoryStatus.values) {
        await pump(t, state(status), size: size, textScale: 1.5, dark: dark);
        expect(t.takeException(), isNull, reason: '$status');
      }
    });
  }

  testWidgets('asks before moving one item', (t) async {
    await pump(t, state(InventoryStatus.ready));
    await t.tap(find.byKey(InventoryKeys.remove(green)));
    await t.pumpAndSettle();
    verifyNever(() => bloc.add(any()));
    await t.tap(find.text(InventoryStrings.move).last);
    await t.pumpAndSettle();
    verify(() => bloc.add(InventoryItemConfirmed(green))).called(1);
  });

  testWidgets('shows an item in Finder', (t) async {
    await pump(t, state(InventoryStatus.ready));
    await t.tap(find.byType(RevealButton).first);
    await t.tap(find.byType(PreviewButton).first);
    verifyInOrder([
      () => finder.add(FinderRevealed(green.path)),
      () => finder.add(FinderPreviewed(green.path)),
    ]);
  });

  testWidgets('red cannot be moved', (t) async {
    await pump(t, state(InventoryStatus.ready));
    final button = t.widget<AppButton>(find.byKey(InventoryKeys.remove(red)));
    expect(button.onPressed, isNull);
  });

  testWidgets('needs a folder before searching projects', (t) async {
    await pump(t, state(InventoryStatus.idle), projects: const []);
    final search = t.widget<AppButton>(find.byKey(InventoryKeys.search));
    expect(search.onPressed, isNull);
    await t.tap(find.byKey(FolderListEditor.addKey(FolderList.projects)));
    verify(() => folders.add(const FolderAddRequested(FolderList.projects)))
        .called(1);
  });

  testWidgets('searches and cancels', (t) async {
    await pump(t, state(InventoryStatus.idle));
    await t.tap(find.byKey(InventoryKeys.search));
    verify(() => bloc.add(const InventorySearchRequested())).called(1);
    await pumpApp(t, const SizedBox());
    await pump(t, state(InventoryStatus.searching));
    await t.tap(find.byKey(InventoryKeys.cancel));
    verify(() => bloc.add(const InventorySearchCancelled())).called(1);
  });

  testWidgets('the empty state and its action share the same axis', (t) async {
    await pump(
      t,
      const InventoryState(
        kind: InventoryKind.installers,
        status: InventoryStatus.ready,
      ),
    );
    final title = t.getCenter(find.text(InventoryStrings.emptyTitle));
    final action = find.text(InventoryStrings.searchAgain);
    expect(t.getCenter(action).dx, closeTo(title.dx, 1));
    expect(find.byKey(InventoryKeys.search), findsNothing);
    await t.tap(action);
    verify(() => bloc.add(const InventorySearchRequested())).called(1);
  });

  testWidgets('a reset is named, explained and confirmed', (t) async {
    const data = InventoryItem(
      paths: ['/Users/ana/.android/avd/Pixel.avd/userdata-qemu.img'],
      type: InventoryType.emulatorData,
      group: 'Pixel',
      sizeBytes: 6000000000,
      risk: RiskLevel.amber,
    );
    await pump(
      t,
      const InventoryState(
        kind: InventoryKind.emulators,
        status: InventoryStatus.ready,
        items: [data],
      ),
    );
    await t.tap(find.byKey(InventoryKeys.remove(data)));
    await t.pumpAndSettle();
    expect(find.text('Resetar "Pixel"?'), findsOneWidget);
    expect(find.textContaining('estado de fábrica na próxima'), findsOneWidget);
    await t.tap(find.text(InventoryStrings.reset).last);
    await t.pumpAndSettle();
    verify(() => bloc.add(const InventoryItemConfirmed(data))).called(1);
  });

  testWidgets('a simulator warns that it is for good', (t) async {
    const simulator = InventoryItem(
      paths: ['/Users/ana/Library/Developer/CoreSimulator/Devices/X'],
      type: InventoryType.simulator,
      group: 'iPhone 17 · iOS 26.5',
      sizeBytes: 1000,
      risk: RiskLevel.amber,
    );
    await pump(
      t,
      const InventoryState(
        kind: InventoryKind.simulators,
        status: InventoryStatus.ready,
        items: [simulator],
      ),
    );
    await t.tap(find.byKey(InventoryKeys.remove(simulator)));
    await t.pumpAndSettle();
    expect(find.textContaining('não é possível desfazer'), findsOneWidget);
    expect(find.textContaining('restaurar pela Lixeira'), findsNothing);
    verifyNever(() => bloc.add(const InventoryItemConfirmed(simulator)));
    await t.tap(find.text(InventoryStrings.deleteForever).last);
    await t.pumpAndSettle();
    verify(() => bloc.add(const InventoryItemConfirmed(simulator))).called(1);
  });

  testWidgets('says why an item stayed', (t) async {
    final ready = state(InventoryStatus.ready);
    await pump(
      t,
      ready,
      next: [
        ready.copyWith(
          notice: InventoryNotice(1, green, skipped: SkipReason.appOpen),
        ),
      ],
    );
    await t.pump();
    expect(
      find.text(InventoryStrings.reason(SkipReason.appOpen)),
      findsOneWidget,
    );
    await t.pumpAndSettle(const Duration(seconds: 10));
  });
}
