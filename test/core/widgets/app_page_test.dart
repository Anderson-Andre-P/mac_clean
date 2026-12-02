import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/theme/app_tokens.dart';
import 'package:mac_clean/core/widgets/app_adaptive_row.dart';
import 'package:mac_clean/core/widgets/app_page.dart';

import '../../helpers/desktop_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('AppPage', () {
    testBothThemes('limits and centres the content on a large window', (
      t,
      dark,
    ) async {
      useDesktopScreen(t, const Size(1920, 1080));
      await pumpApp(
        t,
        AppPage(
          header: const [SizedBox(key: ValueKey('h'), height: 10)],
          itemCount: 1,
          itemBuilder: (_, _) => const SizedBox(height: 10),
        ),
        dark: dark,
      );
      final rect = t.getRect(find.byKey(const ValueKey('h')));
      expect(rect.width, AppSizes.pageMaxWidth);
      expect(rect.center.dx, 960);
    });

    testWidgets('builds rows lazily and keeps the footer in view', (t) async {
      useDesktopScreen(t, minWindow);
      var built = 0;
      await pumpApp(
        t,
        AppPage(
          itemCount: 1000,
          itemBuilder: (_, _) {
            built++;
            return const SizedBox(height: 40);
          },
          footer: const SizedBox(key: ValueKey('f'), height: 20),
        ),
      );
      expect(built, lessThan(60));
      expect(t.getRect(find.byKey(const ValueKey('f'))).bottom, lessThan(480));
    });
  });

  group('AppAdaptiveRow', () {
    Future<void> pump(WidgetTester t, double width) => pumpApp(
      t,
      SizedBox(
        width: width,
        child: const AppAdaptiveRow(
          body: SizedBox(key: ValueKey('b'), height: 20),
          trailing: [SizedBox(key: ValueKey('t'), width: 100, height: 20)],
        ),
      ),
    );

    testWidgets('puts the actions beside the body when they fit', (t) async {
      await pump(t, 700);
      expect(
        t.getTopLeft(find.byKey(const ValueKey('t'))).dx,
        greaterThan(t.getTopRight(find.byKey(const ValueKey('b'))).dx),
      );
    });

    testWidgets('drops the actions below when narrow', (t) async {
      await pump(t, 500);
      expect(
        t.getTopLeft(find.byKey(const ValueKey('t'))).dy,
        greaterThan(t.getBottomLeft(find.byKey(const ValueKey('b'))).dy),
      );
    });

    testWidgets('columns line up across rows, even empty ones', (t) async {
      Widget row(String key, Widget? badge) => AppAdaptiveRow(
        body: SizedBox(key: ValueKey(key), height: 20),
        trailing: [
          AppRowColumn(width: 100, child: badge),
          const AppRowColumn(width: 80, child: Text('1')),
        ],
      );
      await pumpApp(
        t,
        SizedBox(
          width: 800,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [row('a', null), row('b', const Text('badge'))],
          ),
        ),
      );
      expect(
        t.getSize(find.byKey(const ValueKey('a'))).width,
        t.getSize(find.byKey(const ValueKey('b'))).width,
      );
      expect(
        t.getRect(find.text('1').first).right,
        t.getRect(find.text('1').last).right,
      );
    });
  });
}
