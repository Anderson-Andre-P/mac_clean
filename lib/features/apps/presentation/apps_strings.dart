import '../../../core/utils/risk_level.dart';
import '../../../core/utils/skip_reason.dart';
import '../domain/entities/app_file.dart';
import '../../../core/l10n/l10n.dart';

/// User-facing copy of the apps feature.
abstract final class AppsStrings {
  static String get title => L10n.current.appsTitle;
  static String summary(int n, String size) => n == 1
      ? L10n.current.appsSummaryOne(size)
      : L10n.current.appsSummaryOther(n, size);
  static String get search => L10n.current.appsSearch;
  static String get noMatch => L10n.current.appsNoMatch;
  static String get measuring => L10n.current.appsMeasuring;
  static String get system => L10n.current.appsSystem;
  static String get clearCache => L10n.current.appsClearCache;
  static String get uninstall => L10n.current.appsUninstall;
  static String get emptyTitle => L10n.current.appsEmptyTitle;
  static String get emptyMessage => L10n.current.appsEmptyMessage;
  static String get reload => L10n.current.appsReload;
  static String get failureTitle => L10n.current.appsFailureTitle;

  static String sizes(String app, String other) =>
      L10n.current.appsSizes(app, other);
  static String lastUsed(DateTime? date, DateTime now) {
    if (date == null) return L10n.current.appsLastUsedUnknown;
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
    return switch (days) {
      <= 0 => L10n.current.appsUsedToday,
      1 => L10n.current.appsUsedYesterday,
      < 30 => L10n.current.appsUsedDays(days),
      < 60 => L10n.current.appsUsedMonth,
      < 365 => L10n.current.appsUsedMonths(days ~/ 30),
      < 730 => L10n.current.appsUsedYear,
      _ => L10n.current.appsUsedYears(days ~/ 365),
    };
  }

  // Uninstall
  static String uninstallTitle(String name) =>
      L10n.current.appsUninstallTitle(name);
  static String get back => L10n.current.appsBack;
  static String get hint => L10n.current.appsHint;
  static String kind(AppFileKind kind) => switch (kind) {
    AppFileKind.app => L10n.current.appsKindApp,
    AppFileKind.cache => L10n.current.appsKindCache,
    AppFileKind.logs => L10n.current.appsKindLogs,
    AppFileKind.savedState => L10n.current.appsKindSavedState,
    AppFileKind.preferences => L10n.current.appsKindPreferences,
    AppFileKind.data => L10n.current.appsKindData,
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => L10n.current.appsRiskGreen,
    RiskLevel.amber => L10n.current.appsRiskAmber,
    RiskLevel.red => L10n.current.appsRiskRed,
  };
  static String selection(int n, String size) => n == 1
      ? L10n.current.appsSelectionOne(size)
      : L10n.current.appsSelectionOther(n, size);
  static String get move => L10n.current.appsMove;
  static String confirmTitle(String name) =>
      L10n.current.appsConfirmTitle(name);
  static String confirmMessage(int n, String size) =>
      L10n.current.appsConfirmMessage(selection(n, size));

  // Outcome
  static String moved(String size) => L10n.current.appsMoved(size);
  static String get movedNothing => L10n.current.appsMovedNothing;
  static String skipped(int n, SkipReason reason) {
    final why = switch (reason) {
      SkipReason.blocked => L10n.current.appsSkippedBlocked,
      SkipReason.appOpen => L10n.current.appsSkippedAppOpen,
      SkipReason.failed => L10n.current.appsSkippedFailed,
    };
    return n == 1
        ? L10n.current.appsSkippedOne(why)
        : L10n.current.appsSkippedOther(n, why);
  }
}
