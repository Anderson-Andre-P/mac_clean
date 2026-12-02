import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/access/disk_access_bloc.dart';
import 'package:mac_clean/core/access/disk_access_card.dart';
import 'package:mac_clean/features/welcome/presentation/pages/welcome_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/desktop_screen.dart';
import '../../../../helpers/pump_app.dart';

class MockDiskAccessBloc extends MockBloc<DiskAccessEvent, DiskAccessState>
    implements DiskAccessBloc {}

void main() {
  late MockDiskAccessBloc bloc;
  var done = 0;

  setUp(() {
    done = 0;
    bloc = MockDiskAccessBloc();
    whenListen(
      bloc,
      const Stream<DiskAccessState>.empty(),
      initialState: const DiskAccessState(),
    );
  });

  Future<void> pump(WidgetTester t, {bool dark = false}) => pumpApp(
    t,
    BlocProvider<DiskAccessBloc>.value(
      value: bloc,
      child: WelcomePage(onDone: () => done++),
    ),
    dark: dark,
  );

  for (final size in windowSizes) {
    testBothThemes('fits $size with larger text', (t, dark) async {
      useDesktopScreen(t, size);
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await pump(t, dark: dark);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('access is optional', (t) async {
    useDesktopScreen(t);
    await pump(t);
    await t.tap(find.byKey(DiskAccessCard.openKey));
    await t.tap(find.byKey(DiskAccessCard.checkKey));
    verifyInOrder([
      () => bloc.add(const DiskAccessSettingsOpened()),
      () => bloc.add(const DiskAccessChecked()),
    ]);
    await t.tap(find.byKey(WelcomePage.startKey));
    expect(done, 1);
  });
}
