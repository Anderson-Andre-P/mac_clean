import '../../../core/l10n/l10n.dart';

/// User-facing copy of the window frame.
abstract final class HomeStrings {
  static String get appName => L10n.current.homeAppName;
  static String get cleanup => L10n.current.homeCleanup;
  static String get apps => L10n.current.homeApps;
  static String get files => L10n.current.homeFiles;
  static String get spaceMap => L10n.current.homeSpaceMap;
  static String get dev => L10n.current.homeDev;
  static List<String> get fileTabs => [
    L10n.current.homeTabLarge,
    L10n.current.homeTabDuplicates,
    L10n.current.homeTabInstallers,
    L10n.current.homeTabDownloads,
  ];
  static List<String> get devTabs => [
    L10n.current.homeTabCaches,
    L10n.current.homeTabProjects,
    L10n.current.homeTabPackages,
    L10n.current.homeTabEmulators,
    L10n.current.homeTabSimulators,
  ];
  static String get settings => L10n.current.homeSettings;
}
