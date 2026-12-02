import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/features/home/presentation/home_strings.dart';
import 'package:mac_clean/features/home/presentation/pages/home_shell.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  final tapped = <int>[];

  Future<void> pump(WidgetTester t, Size size, bool dark) {
    tapped.clear();
    useDesktopScreen(t, size);
    return pumpApp(
      t,
      HomeShell(
        currentIndex: 0,
        onSelected: tapped.add,
        child: const SizedBox.expand(),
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
}
