import '../application/cleanup_state.dart';
import '../domain/entities/clean_category.dart';
import '../domain/entities/clean_report.dart';
import '../domain/entities/disk_part.dart';
import '../../../core/utils/risk_level.dart';
import '../../../core/l10n/l10n.dart';

/// User-facing copy of the cleanup feature.
abstract final class CleanupStrings {
  /// Key of the rule reasons shown.
  static String get language => L10n.language;

  // Home
  static String homeTitle(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => L10n.current.cleanupHomeTitleMac,
    CleanupScope.dev => L10n.current.cleanupHomeTitleDev,
  };
  static String get diskTitle => L10n.current.cleanupDiskTitle;
  static String diskUsage(String used, String total) =>
      L10n.current.cleanupDiskUsage(used, total);
  static String get diskFreeLabel => L10n.current.cleanupDiskFreeLabel;
  static String get diskRest => L10n.current.cleanupDiskRest;
  static String get diskMeasuringRest => L10n.current.cleanupDiskMeasuringRest;
  static String get measuring => L10n.current.cleanupMeasuring;
  static String get notMeasured => L10n.current.cleanupNotMeasured;
  static String diskPart(DiskPart part) => switch (part) {
    DiskPart.apps => L10n.current.cleanupDiskPartApps,
    DiskPart.documents => L10n.current.cleanupDiskPartDocuments,
    DiskPart.media => L10n.current.cleanupDiskPartMedia,
    DiskPart.appData => L10n.current.cleanupDiskPartAppData,
    DiskPart.development => L10n.current.cleanupDiskPartDevelopment,
  };
  static String get readyTitle => L10n.current.cleanupReadyTitle;
  static String readyMessage(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => L10n.current.cleanupReadyMessageMac,
    CleanupScope.dev => L10n.current.cleanupReadyMessageDev,
  };
  static String get scan => L10n.current.cleanupScan;

  // Scanning
  static String get scanningTitle => L10n.current.cleanupScanningTitle;
  static String get scanningMessage => L10n.current.cleanupScanningMessage;
  static String get cleaningMessage => L10n.current.cleanupCleaningMessage;
  static String foundSoFar(String size) => L10n.current.cleanupFoundSoFar(size);
  static String get cancel => L10n.current.cleanupCancel;

  // Review
  static String get reviewTitle => L10n.current.cleanupReviewTitle;
  static String get reviewHint => L10n.current.cleanupReviewHint;
  static String unreadable(int n) => n == 1
      ? L10n.current.cleanupUnreadableOne
      : L10n.current.cleanupUnreadableOther(n);
  static String get emptyTitle => L10n.current.cleanupEmptyTitle;
  static String get emptyMessage => L10n.current.cleanupEmptyMessage;
  static String get scanAgain => L10n.current.cleanupScanAgain;
  static String get clean => L10n.current.cleanupClean;
  static String get cleanSelected => L10n.current.cleanupCleanSelected;
  static String cleanAllCaches(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => L10n.current.cleanupCleanAllCachesMac,
    CleanupScope.dev => L10n.current.cleanupCleanAllCachesDev,
  };
  static String get expand => L10n.current.cleanupExpand;
  static String get collapse => L10n.current.cleanupCollapse;
  static String items(int n) =>
      n == 1 ? L10n.current.cleanupItemsOne : L10n.current.cleanupItemsOther(n);
  static String selection(int n, String size) => n == 1
      ? L10n.current.cleanupSelectionOne(size)
      : L10n.current.cleanupSelectionOther(n, size);
  static String category(CleanCategory category) => switch (category) {
    CleanCategory.appCaches => L10n.current.cleanupCategoryAppCaches,
    CleanCategory.browserCaches => L10n.current.cleanupCategoryBrowserCaches,
    CleanCategory.logs => L10n.current.cleanupCategoryLogs,
    CleanCategory.devCaches => L10n.current.cleanupCategoryDevCaches,
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => L10n.current.cleanupRiskGreen,
    RiskLevel.amber => L10n.current.cleanupRiskAmber,
    RiskLevel.red => L10n.current.cleanupRiskRed,
  };

  // Confirmation
  static String confirmTitle(String size) =>
      L10n.current.cleanupConfirmTitle(size);
  static String confirmAllTitle(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => L10n.current.cleanupConfirmAllTitleMac,
    CleanupScope.dev => L10n.current.cleanupConfirmAllTitleDev,
  };
  static String confirmMessage(int n, String size) =>
      L10n.current.cleanupConfirmMessage(items(n), size);
  static String confirmAllNote(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => L10n.current.cleanupConfirmAllNoteMac,
    CleanupScope.dev => L10n.current.cleanupConfirmAllNoteDev,
  };
  static String get confirm => L10n.current.cleanupConfirm;

  // Result
  static String get cleaning => L10n.current.cleanupCleaning;
  static String get resultTitle => L10n.current.cleanupResultTitle;
  static String moved(String size) => L10n.current.cleanupMoved(size);
  static String get movedNothing => L10n.current.cleanupMovedNothing;
  static String get trashNote => L10n.current.cleanupTrashNote;
  static String get openTrash => L10n.current.cleanupOpenTrash;
  static String get backToReview => L10n.current.cleanupBackToReview;
  static String get backHome => L10n.current.cleanupBackHome;
  static String get skippedTitle => L10n.current.cleanupSkippedTitle;
  static String skipReason(SkipReason reason) => switch (reason) {
    SkipReason.blocked => L10n.current.cleanupSkipReasonBlocked,
    SkipReason.appOpen => L10n.current.cleanupSkipReasonAppOpen,
    SkipReason.failed => L10n.current.cleanupSkipReasonFailed,
  };

  // Failure
  static String get failureTitle => L10n.current.cleanupFailureTitle;
  static String get retry => L10n.current.cleanupRetry;
}
