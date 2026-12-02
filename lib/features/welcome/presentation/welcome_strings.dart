import '../../../core/l10n/l10n.dart';

/// User-facing copy of the first run.
abstract final class WelcomeStrings {
  static String get title => L10n.current.welcomeTitle;
  static String get subtitle => L10n.current.welcomeSubtitle;
  static List<String> get points => [
    L10n.current.welcomePointTrash,
    L10n.current.welcomePointSafe,
    L10n.current.welcomePointPrivate,
  ];
  static String get start => L10n.current.welcomeStart;
}
