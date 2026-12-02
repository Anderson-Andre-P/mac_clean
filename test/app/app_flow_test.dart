import 'package:flutter/services.dart';
import 'package:mac_clean/app/app.dart';
import 'package:mac_clean/app/navigation/app_router.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/di/injection_container.dart';
import 'package:mac_clean/core/l10n/l10n.dart';
import 'package:mac_clean/core/l10n/language/language_bloc.dart';
import 'package:mac_clean/core/system/disk_usage_probe.dart';
import 'package:mac_clean/core/theme/app_tokens.dart';
import 'package:mac_clean/core/widgets/app_switch.dart';
import 'package:mac_clean/features/apps/presentation/apps_strings.dart';
import 'package:mac_clean/features/cleanup/application/cleanup_state.dart';
import 'package:mac_clean/features/cleanup/presentation/cleanup_strings.dart';
import 'package:mac_clean/features/cleanup/presentation/pages/cleanup_page.dart';
import 'package:mac_clean/features/home/presentation/home_strings.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_kind.dart';
import 'package:mac_clean/features/inventory/presentation/inventory_strings.dart';
import 'package:mac_clean/features/settings/presentation/pages/settings_page.dart';
import 'package:mac_clean/features/settings/presentation/settings_strings.dart';
import 'package:mac_clean/features/space_map/presentation/space_map_strings.dart';
import 'package:mac_clean/features/welcome/presentation/pages/welcome_page.dart';
import 'package:mac_clean/features/welcome/presentation/welcome_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/desktop_screen.dart';

class _FakeProbe extends DiskUsageProbe {
  @override
  Future<int> bytesOf(Iterable<String> paths) async => 1000000000;
}

Future<void> _start(WidgetTester tester, {bool firstRun = false}) async {
  SharedPreferences.setMockInitialValues({
    if (!firstRun) StorageKeys.welcomed: 'done',
  });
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
  tester.platformDispatcher.localeTestValue = const Locale('pt', 'BR');
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  await sl.reset();
  await setupDependencies();
  await sl.unregister<DiskUsageProbe>();
  sl.registerSingleton<DiskUsageProbe>(_FakeProbe());
  useDesktopScreen(tester);
  await tester.pumpWidget(App(router: AppRouter.create()));
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text(HomeStrings.settings));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() async {
    L10n.use(L10n.supported.first);
    await sl.reset();
  });

  testWidgets('the language changes every open screen at once', (t) async {
    await _start(t);
    await t.tap(find.text('Arquivos'));
    await t.pumpAndSettle();
    await t.tap(find.text('Duplicados').first);
    await t.pumpAndSettle();
    await _openSettings(t);
    await t.tap(find.byKey(const ValueKey(AppLanguage.english)));
    await t.pumpAndSettle();
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('Cleanup'), findsOneWidget);
    await t.tap(find.text('Files'));
    await t.pumpAndSettle();
    // Still on the tab it was left on, now in English.
    expect(find.textContaining('Identical files'), findsOneWidget);
    expect(find.text('Installers'), findsOneWidget);
    await t.tap(find.text('Cleanup'));
    await t.pumpAndSettle();
    expect(find.text('400 GB used of 494 GB'), findsOneWidget);
    await _openSettings(t);
    await t.tap(find.byKey(const ValueKey(AppLanguage.system)));
    await t.pumpAndSettle();
    expect(find.text('APARÊNCIA'), findsOneWidget);
  });

  testWidgets('without a choice it follows macOS', (t) async {
    await _start(t);
    t.platformDispatcher.localesTestValue = const [Locale('de')];
    t.platformDispatcher.localeTestValue = const Locale('de');
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    t.binding.handleLocaleChanged();
    await t.pumpAndSettle();
    expect(find.text('Cleanup'), findsOneWidget);
  });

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

  testWidgets('the first run welcomes once', (t) async {
    await _start(t, firstRun: true);
    expect(find.text(WelcomeStrings.title), findsOneWidget);
    await t.tap(find.byKey(WelcomePage.startKey));
    await t.pumpAndSettle();
    expect(find.byType(CleanupPage), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString(StorageKeys.welcomed),
      'done',
    );
  });

  testWidgets('every section and tab opens', (t) async {
    await _start(t);
    await _openSettings(t);
    await t.tap(find.byType(AppSwitch));
    await t.pumpAndSettle();
    await t.tap(find.text(HomeStrings.files));
    await t.pumpAndSettle();
    final kinds = {
      HomeStrings.fileTabs[0]: InventoryKind.largeFiles,
      HomeStrings.fileTabs[1]: InventoryKind.duplicates,
      HomeStrings.fileTabs[2]: InventoryKind.installers,
      HomeStrings.fileTabs[3]: InventoryKind.oldDownloads,
      HomeStrings.devTabs[1]: InventoryKind.projects,
      HomeStrings.devTabs[2]: InventoryKind.packages,
      HomeStrings.devTabs[3]: InventoryKind.emulators,
      HomeStrings.devTabs[4]: InventoryKind.simulators,
    };
    for (final MapEntry(key: tab, value: kind) in kinds.entries) {
      if (kind == InventoryKind.projects) {
        await t.tap(find.text(HomeStrings.dev));
        await t.pumpAndSettle();
      }
      await t.tap(find.text(tab).first);
      await t.pumpAndSettle();
      expect(find.text(InventoryStrings.hint(kind)), findsOneWidget);
    }
    await t.tap(find.text(HomeStrings.spaceMap));
    await t.pumpAndSettle();
    expect(find.text(SpaceMapStrings.title), findsOneWidget);
  });

  testWidgets('settings fits the smallest window, in English too', (t) async {
    await _start(t);
    await _openSettings(t);
    await t.tap(find.byKey(const ValueKey(AppLanguage.english)));
    await t.pumpAndSettle();
    t.view.physicalSize = minWindow;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('settings shows the version and switches the theme', (t) async {
    await _start(t);
    // Tall enough for the whole page: its content is built lazily.
    t.view.physicalSize = const Size(1180, 1600);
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
