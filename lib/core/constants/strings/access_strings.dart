import '../../l10n/l10n.dart';

/// User-facing copy of Full Disk Access.
abstract final class AccessStrings {
  static String get title => L10n.current.accessTitle;
  static String get hint => L10n.current.accessHint;
  static String get granted => L10n.current.accessGranted;
  static String get missing => L10n.current.accessMissing;
  static String get open => L10n.current.accessOpen;
  static String get check => L10n.current.accessCheck;
}
