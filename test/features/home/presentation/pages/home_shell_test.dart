import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/dev_mode/dev_mode_bloc.dart';
import 'package:mac_clean/features/home/presentation/home_strings.dart';
import 'package:mac_clean/features/home/presentation/pages/home_shell.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockDevModeBloc extends MockBloc<DevModeEvent, DevModeState>
    implements DevModeBloc {}

void main() {
  final tapped = <int>[];

  Future<void> pump(
    WidgetTester t,
    Size size,
    bool dark, {
    bool devMode = false,
  }) {
    final bloc = MockDevModeBloc();
    whenListen(
      bloc,
      const Stream<DevModeState>.empty(),
      initialState: DevModeState(enabled: devMode),
    );
    tapped.clear();
    useDesktopScreen(t, size);
    return pumpApp(
      t,
      BlocProvider<DevModeBloc>.value(
        value: bloc,
        child: HomeShell(
          currentIndex: 0,
          onSelected: tapped.add,
          child: const SizedBox.expand(),
        ),
      ),
      dark: dark,
    );
  }

  testBothThemes('shows labels on a wide window', (t, dark) async {
    await pump(t, const Size(900, 700), dark);
    expect(find.text(HomeStrings.appName), findsOneWidget);
    await t.tap(find.text(HomeStrings.apps));
    expect(tapped, [1]);
  });

  testBothThemes('collapses to icons with tooltips when narrow', (
    t,
    dark,
  ) async {
    await pump(t, const Size(899, 700), dark);
    expect(find.text(HomeStrings.appName), findsNothing);
    await t.tap(find.byTooltip(HomeStrings.apps));
    expect(tapped, [1]);
  });

  testWidgets('Dev shows only in Dev Mode, keeping the other branches', (
    t,
  ) async {
    await pump(t, const Size(1180, 760), false);
    expect(find.text(HomeStrings.dev), findsNothing);
    await t.tap(find.text(HomeStrings.settings));
    expect(tapped, [3]);

    await pump(t, const Size(1180, 760), false, devMode: true);
    await t.pump();
    await t.tap(find.text(HomeStrings.dev));
    expect(tapped, [2]);
  });
}
