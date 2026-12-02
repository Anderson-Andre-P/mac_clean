import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/finder/finder_bloc.dart';
import 'package:mac_clean/core/finder/reveal_button.dart';
import 'package:mac_clean/features/space_map/application/space_map_bloc.dart';
import 'package:mac_clean/features/space_map/domain/entities/space_entry.dart';
import 'package:mac_clean/features/space_map/presentation/pages/space_map_page.dart';
import 'package:mac_clean/features/space_map/presentation/space_map_keys.dart';
import 'package:mac_clean/features/space_map/presentation/space_map_strings.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockSpaceMapBloc extends MockBloc<SpaceMapEvent, SpaceMapState>
    implements SpaceMapBloc {}

class MockFinderBloc extends MockBloc<FinderRevealed, int>
    implements FinderBloc {}

void main() {
  const entries = [
    SpaceEntry(
      path: '/h/Library',
      isFolder: true,
      sizeBytes: 5000000000,
      partial: true,
    ),
    SpaceEntry(path: '/h/Pictures', isFolder: true),
  ];
  late MockSpaceMapBloc bloc;

  setUpAll(() => registerFallbackValue(const SpaceMapOpened()));
  late MockFinderBloc finder;
  setUpAll(() => registerFallbackValue(const FinderRevealed('/')));
  setUp(() {
    bloc = MockSpaceMapBloc();
    finder = MockFinderBloc();
  });

  Future<void> pump(
    WidgetTester t,
    SpaceMapState state, {
    Size size = const Size(1180, 760),
    double textScale = 1,
    bool dark = false,
  }) async {
    useDesktopScreen(t, size);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    whenListen(bloc, const Stream<SpaceMapState>.empty(), initialState: state);
    await pumpApp(
      t,
      MultiBlocProvider(
        providers: [
          BlocProvider<SpaceMapBloc>.value(value: bloc),
          BlocProvider<FinderBloc>.value(value: finder),
        ],
        child: const SpaceMapPage(),
      ),
      dark: dark,
    );
  }

  for (final size in windowSizes) {
    testBothThemes('fits $size with larger text', (t, dark) async {
      for (final status in SpaceMapStatus.values) {
        await pump(
          t,
          SpaceMapState(
            status: status,
            trail: const ['/h', '/h/x'],
            entries: status == SpaceMapStatus.measuring ? entries : const [],
          ),
          size: size,
          textScale: 1.5,
          dark: dark,
        );
        expect(t.takeException(), isNull, reason: '$status');
      }
    });
  }

  testWidgets('a dialog shows the progress and can be stopped', (t) async {
    await pump(
      t,
      const SpaceMapState(
        status: SpaceMapStatus.measuring,
        trail: ['/h'],
        entries: entries,
      ),
    );
    expect(find.text(SpaceMapStrings.progress(1, 2)), findsOneWidget);
    await t.tap(find.byKey(SpaceMapKeys.stop));
    verify(() => bloc.add(const SpaceMapCancelled())).called(1);
  });

  testWidgets('starts, opens a folder and goes back', (t) async {
    await pump(t, const SpaceMapState());
    await t.tap(find.byKey(SpaceMapKeys.start));
    await pumpApp(t, const SizedBox());
    await pump(
      t,
      const SpaceMapState(
        status: SpaceMapStatus.ready,
        trail: ['/h', '/h/x'],
        entries: entries,
      ),
    );
    expect(find.text(SpaceMapStrings.partial), findsOneWidget);
    await t.tap(find.byKey(SpaceMapKeys.open('/h/Library')));
    await t.tap(find.byType(RevealButton).first);
    verify(() => finder.add(const FinderRevealed('/h/Library'))).called(1);
    await t.tap(find.byKey(SpaceMapKeys.back));
    verifyInOrder([
      () => bloc.add(const SpaceMapOpened()),
      () => bloc.add(const SpaceMapOpened('/h/Library')),
      () => bloc.add(const SpaceMapClosed()),
    ]);
  });
}
