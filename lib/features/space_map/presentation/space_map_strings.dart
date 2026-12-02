import '../../../core/l10n/l10n.dart';

/// User-facing copy of the space map.
abstract final class SpaceMapStrings {
  static String get title => L10n.current.spaceMapTitle;
  static String get hint => L10n.current.spaceMapHint;
  static String get search => L10n.current.spaceMapSearch;
  static String get noMatch => L10n.current.spaceMapNoMatch;
  static String get start => L10n.current.spaceMapStart;
  static String get back => L10n.current.spaceMapBack;
  static String get measuringTitle => L10n.current.spaceMapMeasuringTitle;
  static String get measuringMessage => L10n.current.spaceMapMeasuringMessage;
  static String progress(int done, int total) =>
      L10n.current.spaceMapProgress(done, total);
  static String get stop => L10n.current.spaceMapStop;
  static String get notMeasured => L10n.current.spaceMapNotMeasured;
  static String get partial => L10n.current.spaceMapPartial;
  static String get home => L10n.current.spaceMapHome;
  static String get emptyTitle => L10n.current.spaceMapEmptyTitle;
  static String get emptyMessage => L10n.current.spaceMapEmptyMessage;
  static String get failureTitle => L10n.current.spaceMapFailureTitle;
  static String get open => L10n.current.spaceMapOpen;
}
