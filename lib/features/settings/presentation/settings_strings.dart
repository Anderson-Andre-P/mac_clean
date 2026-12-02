import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language/language_bloc.dart';

/// User-facing copy of the settings feature.
abstract final class SettingsStrings {
  static String get title => L10n.current.settingsTitle;
  static String get appearance => L10n.current.settingsAppearance;
  static String get themeSystem => L10n.current.settingsThemeSystem;
  static String get themeLight => L10n.current.settingsThemeLight;
  static String get themeDark => L10n.current.settingsThemeDark;
  static String get language => L10n.current.settingsLanguage;
  static String languageName(AppLanguage language) => switch (language) {
    AppLanguage.system => L10n.current.settingsLanguageSystem,
    AppLanguage.portuguese => L10n.current.settingsLanguagePortuguese,
    AppLanguage.english => L10n.current.settingsLanguageEnglish,
  };
  static String get devMode => L10n.current.settingsDevMode;
  static String get devModeHint => L10n.current.settingsDevModeHint;
  static String get limits => L10n.current.settingsLimits;
  static String get largeLabel => L10n.current.settingsLargeLabel;
  static String get downloadLabel => L10n.current.settingsDownloadLabel;
  static String get idleLabel => L10n.current.settingsIdleLabel;
  static String megabytes(int n) =>
      n >= 1000 ? gigabytes(n ~/ 1000) : L10n.current.settingsMegabytes(n);
  static String gigabytes(int n) => L10n.current.settingsGigabytes(n);
  static String days(int n) => L10n.current.settingsDays(n);
  static String get protectedFolders => L10n.current.settingsProtectedFolders;
  static String get protectedHint => L10n.current.settingsProtectedHint;
  static String get about => L10n.current.settingsAbout;

  static String version(String version, String build) =>
      L10n.current.settingsVersion(version, build);
}
