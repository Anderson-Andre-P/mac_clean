// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeTitle => 'Welcome to Mac Clean';

  @override
  String get welcomeSubtitle =>
      'Free up space in a few clicks, with no surprises.';

  @override
  String get welcomePointTrash =>
      'Everything goes to the Trash: you can restore it until you empty it.';

  @override
  String get welcomePointSafe =>
      'Source code, .git and keys are never removed.';

  @override
  String get welcomePointPrivate =>
      'Nothing leaves your Mac: no account, no internet and no telemetry.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get cleanupHomeTitleMac => 'Home';

  @override
  String get cleanupHomeTitleDev => 'Development caches';

  @override
  String get cleanupDiskTitle => 'Mac disk';

  @override
  String cleanupDiskUsage(Object used, Object total) {
    return '$used used of $total';
  }

  @override
  String get cleanupDiskFreeLabel => 'Free';

  @override
  String get cleanupDiskRest => 'macOS and other';

  @override
  String get cleanupDiskMeasuringRest => 'Still measuring';

  @override
  String get cleanupMeasuring => 'Measuring…';

  @override
  String get cleanupNotMeasured => 'Not measured';

  @override
  String get cleanupDiskPartApps => 'Apps';

  @override
  String get cleanupDiskPartDocuments => 'Documents';

  @override
  String get cleanupDiskPartMedia => 'Photos, videos and music';

  @override
  String get cleanupDiskPartAppData => 'App data';

  @override
  String get cleanupDiskPartDevelopment => 'Development';

  @override
  String get cleanupReadyTitle => 'Ready to look for space';

  @override
  String get cleanupReadyMessageMac =>
      'We will analyze caches and logs in your Library folder. Nothing is removed in this step.';

  @override
  String get cleanupReadyMessageDev =>
      'We will analyze Gradle, npm, CocoaPods, Android and Xcode caches. Nothing is removed in this step.';

  @override
  String get cleanupScan => 'Scan now';

  @override
  String get cleanupScanningTitle => 'Scan in progress';

  @override
  String get cleanupScanningMessage =>
      'Looking for recoverable space. Nothing is removed in this step.';

  @override
  String get cleanupCleaningMessage =>
      'Each item is checked again before it is moved.';

  @override
  String cleanupFoundSoFar(Object size) {
    return '$size found so far';
  }

  @override
  String get cleanupCancel => 'Cancel';

  @override
  String get cleanupReviewTitle => 'Review';

  @override
  String get cleanupReviewHint =>
      'Only safe items come selected. Everything goes to the Trash and can be restored until you empty it.';

  @override
  String get cleanupUnreadableOne =>
      '1 location could not be read for lack of permission.';

  @override
  String cleanupUnreadableOther(Object n) {
    return '$n locations could not be read for lack of permission.';
  }

  @override
  String get cleanupEmptyTitle => 'Your Mac is in order';

  @override
  String get cleanupEmptyMessage => 'We found no safe items to remove.';

  @override
  String get cleanupScanAgain => 'Scan again';

  @override
  String get cleanupClean => 'Clean';

  @override
  String get cleanupCleanSelected => 'Clean selected';

  @override
  String get cleanupCleanAllCachesMac => 'Clean all caches';

  @override
  String get cleanupCleanAllCachesDev => 'Clean all Dev caches';

  @override
  String get cleanupExpand => 'Show items';

  @override
  String get cleanupCollapse => 'Hide items';

  @override
  String get cleanupItemsOne => '1 item';

  @override
  String cleanupItemsOther(Object n) {
    return '$n items';
  }

  @override
  String cleanupSelectionOne(Object size) {
    return '1 item · $size';
  }

  @override
  String cleanupSelectionOther(Object n, Object size) {
    return '$n items · $size';
  }

  @override
  String get cleanupCategoryAppCaches => 'App caches';

  @override
  String get cleanupCategoryBrowserCaches => 'Browser caches';

  @override
  String get cleanupCategoryLogs => 'Logs';

  @override
  String get cleanupCategoryDevCaches => 'Development caches';

  @override
  String get cleanupRiskGreen => 'Safe';

  @override
  String get cleanupRiskAmber => 'Review';

  @override
  String get cleanupRiskRed => 'Blocked';

  @override
  String cleanupConfirmTitle(Object size) {
    return 'Move $size to the Trash?';
  }

  @override
  String get cleanupConfirmAllTitleMac => 'Clean all Mac caches?';

  @override
  String get cleanupConfirmAllTitleDev => 'Clean all Dev caches?';

  @override
  String cleanupConfirmMessage(Object items, Object size) {
    return '$items, $size in total. You can restore everything from the Trash until you empty it.';
  }

  @override
  String get cleanupConfirmAllNoteMac => 'Development caches are not included.';

  @override
  String get cleanupConfirmAllNoteDev =>
      'Builds, projects and emulators are not included.';

  @override
  String get cleanupConfirm => 'Move to Trash';

  @override
  String get cleanupCleaning => 'Moving to the Trash…';

  @override
  String get cleanupResultTitle => 'Cleanup finished';

  @override
  String cleanupMoved(Object size) {
    return '$size moved to the Trash';
  }

  @override
  String get cleanupMovedNothing => 'Nothing was moved';

  @override
  String get cleanupTrashNote =>
      'Disk space is only freed when you empty the Trash.';

  @override
  String get cleanupOpenTrash => 'Open Trash';

  @override
  String get cleanupBackToReview => 'Back to review';

  @override
  String get cleanupBackHome => 'Back to home';

  @override
  String get cleanupSkippedTitle => 'Could not be moved';

  @override
  String get cleanupSkipReasonBlocked => 'Blocked by the protection';

  @override
  String get cleanupSkipReasonAppOpen =>
      'The app or process is open. Close it and try again';

  @override
  String get cleanupSkipReasonFailed => 'macOS did not allow the move';

  @override
  String get cleanupFailureTitle => 'Something went wrong';

  @override
  String get cleanupRetry => 'Try again';

  @override
  String get homeAppName => 'Mac Clean';

  @override
  String get homeCleanup => 'Cleanup';

  @override
  String get homeApps => 'Applications';

  @override
  String get homeFiles => 'Files';

  @override
  String get homeSpaceMap => 'Map';

  @override
  String get homeDev => 'Dev';

  @override
  String get homeTabLarge => 'Large';

  @override
  String get homeTabDuplicates => 'Duplicates';

  @override
  String get homeTabInstallers => 'Installers';

  @override
  String get homeTabDownloads => 'Downloads';

  @override
  String get homeTabCaches => 'Caches';

  @override
  String get homeTabProjects => 'Projects';

  @override
  String get homeTabPackages => 'APKs';

  @override
  String get homeTabEmulators => 'Emulators';

  @override
  String get homeTabSimulators => 'Simulators';

  @override
  String get homeSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDevMode => 'Dev Mode';

  @override
  String get settingsDevModeHint =>
      'Shows the Dev tab, to clean caches of programming tools.';

  @override
  String get settingsLimits => 'Limits';

  @override
  String get settingsLargeLabel => 'Large file from';

  @override
  String get settingsDownloadLabel => 'Old download after';

  @override
  String get settingsIdleLabel => 'Idle project after';

  @override
  String settingsMegabytes(Object n) {
    return '$n MB';
  }

  @override
  String settingsGigabytes(Object n) {
    return '$n GB';
  }

  @override
  String settingsDays(Object n) {
    return '$n days';
  }

  @override
  String get settingsProtectedFolders => 'Protected folders';

  @override
  String get settingsProtectedHint =>
      'The app never removes anything from these folders. Use it to ignore projects too.';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(Object version, Object build) {
    return 'Version $version ($build)';
  }

  @override
  String get spaceMapTitle => 'Space map';

  @override
  String get spaceMapHint =>
      'See what takes up your folder. This screen only shows; nothing is removed here.';

  @override
  String get spaceMapSearch => 'Search this folder by name or extension';

  @override
  String get spaceMapNoMatch => 'Nothing with that name in this folder.';

  @override
  String get spaceMapStart => 'Analyze';

  @override
  String get spaceMapBack => 'Back';

  @override
  String get spaceMapMeasuringTitle => 'Mapping in progress';

  @override
  String get spaceMapMeasuringMessage =>
      'Measuring the size of each folder. Nothing is removed.';

  @override
  String spaceMapProgress(Object done, Object total) {
    return '$done of $total items measured';
  }

  @override
  String get spaceMapStop => 'Stop and see what was measured';

  @override
  String get spaceMapNotMeasured => 'Not measured';

  @override
  String get spaceMapPartial => 'Partial';

  @override
  String get spaceMapHome => 'Your folder';

  @override
  String get spaceMapEmptyTitle => 'Empty folder';

  @override
  String get spaceMapEmptyMessage => 'There is nothing here.';

  @override
  String get spaceMapFailureTitle => 'Could not open';

  @override
  String get spaceMapOpen => 'Open';

  @override
  String get inventoryTitleProjects => 'Projects and builds';

  @override
  String get inventoryTitlePackages => 'APKs and AABs';

  @override
  String get inventoryTitleEmulators => 'Android emulators';

  @override
  String get inventoryTitleSimulators => 'iOS simulators';

  @override
  String get inventoryTitleLargeFiles => 'Large files';

  @override
  String get inventoryTitleDuplicates => 'Duplicates';

  @override
  String get inventoryTitleInstallers => 'Installers';

  @override
  String get inventoryTitleOldDownloads => 'Old downloads';

  @override
  String get inventoryHintProjects =>
      'Generated folders (build, node_modules, Pods) of your projects. Source code, .git and keys are never included.';

  @override
  String get inventoryHintPackages =>
      'Packages in Downloads, Desktop, Documents and the project folders. Make sure it is not a release you still use.';

  @override
  String get inventoryHintEmulators =>
      'Delete the whole emulator, reset it to factory state or clear only its cache. Close the emulator first; Android Studio is not needed.';

  @override
  String get inventoryHintSimulators =>
      'Xcode simulators, deleted by Apple\'s tool. They do not go to the Trash: the deletion is permanent. Close the simulator first.';

  @override
  String get inventoryHintLargeFiles =>
      'Personal files from the size chosen in Settings. The Library and repositories are left out.';

  @override
  String get inventoryHintDuplicates =>
      'Identical files of 10 MB or more. The last copy is never removed.';

  @override
  String get inventoryHintInstallers =>
      '.dmg, .pkg, .iso, .xip and .zip files in Downloads, Desktop and Documents. A .zip may hold something of yours: check it first.';

  @override
  String get inventoryHintOldDownloads =>
      'Files in Downloads unchanged for longer than the period chosen in Settings.';

  @override
  String get inventoryOneByOne => 'Each item is removed individually.';

  @override
  String get inventorySearch => 'Search';

  @override
  String get inventorySearchAgain => 'Search again';

  @override
  String get inventorySearchingTitle => 'Scan in progress';

  @override
  String inventorySearching(Object title) {
    return 'Searching $title. This may take a few minutes and nothing is removed in this step.';
  }

  @override
  String get inventoryRemoving => 'Removing…';

  @override
  String get inventoryDeletingMessage =>
      'The simulator is checked before it is deleted.';

  @override
  String get inventoryMoving => 'Moving to the Trash…';

  @override
  String get inventoryMovingMessage =>
      'The item is checked again before it goes.';

  @override
  String get inventoryCancel => 'Cancel';

  @override
  String get inventoryEmptyTitle => 'Nothing found';

  @override
  String get inventoryEmptyMessage => 'There is nothing to remove here.';

  @override
  String get inventoryNoFolders =>
      'Choose at least one folder to look for projects.';

  @override
  String get inventoryProjectFolders => 'Project folders';

  @override
  String get inventoryFailureTitle => 'Something went wrong';

  @override
  String get inventoryMove => 'Move to Trash';

  @override
  String inventorySummaryOne(Object size) {
    return '1 item · $size';
  }

  @override
  String inventorySummaryOther(Object n, Object size) {
    return '$n items · $size';
  }

  @override
  String get inventoryTypeBuild => 'Build';

  @override
  String get inventoryTypeDependencies => 'Dependencies';

  @override
  String get inventoryTypePackage => 'Android package';

  @override
  String get inventoryTypeEmulator => 'Emulator with data';

  @override
  String get inventoryTypeEmulatorCache => 'Cache only';

  @override
  String get inventoryTypeEmulatorData => 'Data only: back to factory state';

  @override
  String get inventoryTypeSimulator => 'Simulator with apps and data';

  @override
  String get inventoryTypeFile => 'File';

  @override
  String get inventoryTypeDuplicate => 'Copy';

  @override
  String get inventoryTypeInstaller => 'Installer';

  @override
  String get inventoryTypeDownload => 'Download';

  @override
  String get inventoryRiskGreen => 'Safe';

  @override
  String get inventoryRiskAmber => 'Review';

  @override
  String get inventoryRiskRed => 'Blocked';

  @override
  String inventoryModifiedOn(Object day, Object month, Object year) {
    return 'modified $month/$day/$year';
  }

  @override
  String get inventoryReset => 'Reset emulator';

  @override
  String get inventoryDeleteForever => 'Delete permanently';

  @override
  String inventoryConfirmTitleEmulatorData(Object name) {
    return 'Reset \"$name\"?';
  }

  @override
  String inventoryConfirmTitleSimulator(Object name) {
    return 'Delete \"$name\" forever?';
  }

  @override
  String inventoryConfirmTitle(Object name) {
    return 'Move \"$name\"?';
  }

  @override
  String inventoryConfirmSimulator(Object size) {
    return '$size. The simulator and the apps and data inside it will be deleted forever. They do not go to the Trash and this cannot be undone.';
  }

  @override
  String get inventoryConfirmMessageEmulator =>
      'The apps and data inside the emulator go with it. ';

  @override
  String get inventoryConfirmMessageEmulatorData =>
      'Apps, accounts, data and snapshots return to factory state the next time it opens. The SD card and the settings stay. ';

  @override
  String get inventoryConfirmMessageDependencies =>
      'They will be downloaded again when needed. ';

  @override
  String get inventoryConfirmMessageBuild =>
      'It will be generated again on the next build. ';

  @override
  String inventoryConfirmMove(Object size, Object note) {
    return '$size. ${note}You can restore it from the Trash until you empty it.';
  }

  @override
  String inventoryDoneEmulatorData(Object size) {
    return 'Emulator reset: $size in the Trash';
  }

  @override
  String inventoryDoneSimulator(Object size) {
    return 'Simulator deleted: $size';
  }

  @override
  String inventoryDone(Object size) {
    return '$size moved to the Trash';
  }

  @override
  String get inventoryNotMoved => 'Nothing was removed';

  @override
  String get inventoryReasonBlocked => 'Blocked by the protection.';

  @override
  String get inventoryReasonAppOpen => 'It is open. Close it and try again.';

  @override
  String get inventoryReasonFailed => 'macOS did not allow it.';

  @override
  String get appsTitle => 'Applications';

  @override
  String appsSummaryOne(Object size) {
    return '1 app · $size';
  }

  @override
  String appsSummaryOther(Object n, Object size) {
    return '$n apps · $size';
  }

  @override
  String get appsSearch => 'Search applications';

  @override
  String get appsNoMatch => 'No application with that name.';

  @override
  String get appsMeasuring => 'Calculating…';

  @override
  String get appsSystem => 'Comes with macOS or cannot be removed';

  @override
  String get appsClearCache => 'Clear cache';

  @override
  String get appsUninstall => 'Uninstall';

  @override
  String get appsEmptyTitle => 'No apps found';

  @override
  String get appsEmptyMessage =>
      'There are no apps in the Applications folder.';

  @override
  String get appsReload => 'Refresh';

  @override
  String get appsFailureTitle => 'Something went wrong';

  @override
  String appsSizes(Object app, Object other) {
    return 'App $app · Data and caches $other';
  }

  @override
  String get appsLastUsedUnknown => 'Last use unknown';

  @override
  String get appsUsedToday => 'Used today';

  @override
  String get appsUsedYesterday => 'Used yesterday';

  @override
  String appsUsedDays(Object days) {
    return 'Used $days days ago';
  }

  @override
  String get appsUsedMonth => 'Used 1 month ago';

  @override
  String appsUsedMonths(Object n) {
    return 'Used $n months ago';
  }

  @override
  String get appsUsedYear => 'Used 1 year ago';

  @override
  String appsUsedYears(Object n) {
    return 'Used $n years ago';
  }

  @override
  String appsUninstallTitle(Object name) {
    return 'Uninstall $name';
  }

  @override
  String get appsBack => 'Back to apps';

  @override
  String get appsHint =>
      'Data and preferences do not come selected. Select them one by one to remove everything. Apps that require a password must be removed in Finder.';

  @override
  String get appsKindApp => 'Application';

  @override
  String get appsKindCache => 'Cache';

  @override
  String get appsKindLogs => 'Logs';

  @override
  String get appsKindSavedState => 'Window state';

  @override
  String get appsKindPreferences => 'Preferences';

  @override
  String get appsKindData => 'App data';

  @override
  String get appsRiskGreen => 'Safe';

  @override
  String get appsRiskAmber => 'Review';

  @override
  String get appsRiskRed => 'Blocked';

  @override
  String appsSelectionOne(Object size) {
    return '1 item · $size';
  }

  @override
  String appsSelectionOther(Object n, Object size) {
    return '$n items · $size';
  }

  @override
  String get appsMove => 'Move to Trash';

  @override
  String appsConfirmTitle(Object name) {
    return 'Move items of $name?';
  }

  @override
  String appsConfirmMessage(Object selection) {
    return '$selection. You can restore it from the Trash until you empty it.';
  }

  @override
  String appsMoved(Object size) {
    return '$size moved to the Trash';
  }

  @override
  String get appsMovedNothing => 'Nothing was moved';

  @override
  String get appsSkippedBlocked => 'blocked by the protection';

  @override
  String get appsSkippedAppOpen => 'the app is open, close it and try again';

  @override
  String get appsSkippedFailed =>
      'macOS did not allow it; if it asks for a password, remove it in Finder';

  @override
  String appsSkippedOne(Object why) {
    return '1 item stayed: $why.';
  }

  @override
  String appsSkippedOther(Object n, Object why) {
    return '$n items stayed: $why.';
  }

  @override
  String get folderAdd => 'Choose folder';

  @override
  String get folderReveal => 'Show in Finder';

  @override
  String get folderPreview => 'Preview';

  @override
  String get folderRemove => 'Remove from list';

  @override
  String get accessTitle => 'Full Disk Access';

  @override
  String get accessHint =>
      'Optional. Without it, macOS hides some folders from the app. After allowing it, you may need to reopen Mac Clean.';

  @override
  String get accessGranted => 'Allowed';

  @override
  String get accessMissing => 'Not allowed';

  @override
  String get accessOpen => 'Open Settings';

  @override
  String get accessCheck => 'Check again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'Got it';

  @override
  String get commonClose => 'Close';

  @override
  String get commonClearSearch => 'Clear search';

  @override
  String get commonPendingChangesOne => '1 pending change';

  @override
  String commonPendingChangesOther(Object n) {
    return '$n pending changes';
  }

  @override
  String commonErrorCode(Object code) {
    return 'If it persists, report the code $code.';
  }

  @override
  String get commonRetry => 'Try again';

  @override
  String get failureStorage => 'Could not access the data on this Mac.';

  @override
  String get failureNetwork => 'No connection. Try again shortly.';

  @override
  String get failureUnexpected => 'Something went wrong. Try again.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguagePortuguese => 'Português (Brasil)';

  @override
  String get settingsLanguageEnglish => 'English';
}
