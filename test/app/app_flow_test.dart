import 'package:flutter/services.dart';
import 'package:mac_clean/app/app.dart';
import 'package:mac_clean/app/navigation/app_router.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/di/injection_container.dart';
import 'package:mac_clean/core/theme/app_tokens.dart';
import 'package:mac_clean/core/widgets/app_switch.dart';
import 'package:mac_clean/features/apps/presentation/apps_strings.dart';
import 'package:mac_clean/features/cleanup/application/cleanup_state.dart';
import 'package:mac_clean/features/cleanup/presentation/cleanup_strings.dart';
import 'package:mac_clean/features/cleanup/presentation/pages/cleanup_page.dart';
import 'package:mac_clean/features/home/presentation/home_strings.dart';
import 'package:mac_clean/features/settings/presentation/pages/settings_page.dart';
import 'package:mac_clean/features/settings/presentation/settings_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/desktop_screen.dart';

Future<void> _start(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'Mac Clean',
    packageName: 'com.macclean.app',
    version: '0.1.0',
    buildNumber: '1',
    buildSignature: '',
  );
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('mac_clean/system'),
    (call) async => switch (call.method) {
      'diskSpace' => {'total': 494000000000, 'free': 94000000000},
      'installedApps' => <Object?>[],
      _ => null,
    },
  );
  await sl.reset();
  await setupDependencies();
  useDesktopScreen(tester);
  await tester.pumpWidget(App(router: AppRouter.create()));
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text(HomeStrings.settings));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => sl.reset());

  testWidgets('opens on the cleanup home with the disk of the Mac', (t) async {
    await _start(t);
    expect(find.byType(CleanupPage), findsOneWidget);
    expect(find.text(CleanupStrings.readyTitle), findsOneWidget);
    expect(find.text('400 GB usados de 494 GB'), findsOneWidget);
  });

  testWidgets('tokens keep their size when the window is resized', (t) async {
    await _start(t);
    expect(AppSpacing.lg, 16);
    t.view.physicalSize = const Size(1600, 1000);
    await t.pumpAndSettle();
    expect(AppSpacing.lg, 16);
    expect(AppSizes.sidebar, 232);
    expect(t.takeException(), isNull);
  });

  testWidgets('the sidebar opens the apps', (t) async {
    await _start(t);
    await t.tap(find.text(HomeStrings.apps));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.emptyTitle), findsOneWidget);
  });

  testWidgets('turning Dev Mode on shows the Dev section', (t) async {
    await _start(t);
    expect(find.text(HomeStrings.dev), findsNothing);
    await _openSettings(t);
    await t.tap(find.byType(AppSwitch));
    await t.pumpAndSettle();
    await t.tap(find.text(HomeStrings.dev));
    await t.pumpAndSettle();
    expect(
      find.text(CleanupStrings.homeTitle(CleanupScope.dev)),
      findsOneWidget,
    );
  });

  testWidgets('settings shows the version and switches the theme', (t) async {
    await _start(t);
    await _openSettings(t);
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
    for (final (label, brightness) in [
      (SettingsStrings.themeDark, Brightness.dark),
      (SettingsStrings.themeLight, Brightness.light),
    ]) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
      final context = t.element(find.byType(SettingsPage));
      expect(Theme.of(context).brightness, brightness);
    }
    expect(
      (await SharedPreferences.getInstance()).getString(StorageKeys.themeMode),
      'light',
    );
  });
}
