import 'dart:ui';

import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

/// The texts of the language in use. Only `*_strings.dart` files read it.
abstract final class L10n {
  static const supported = [Locale('pt', 'BR'), Locale('en')];

  static AppLocalizations _current = lookupAppLocalizations(const Locale('pt'));

  static AppLocalizations get current => _current;

  /// `pt` or `en`.
  static String get language => _current.localeName;

  static void use(Locale locale) {
    _current = lookupAppLocalizations(Locale(locale.languageCode));
    // Numbers of `core/utils` follow it.
    Intl.defaultLocale = language;
  }

  /// Portuguese for Portuguese speakers, English for everyone else.
  static Locale resolve(Locale system) =>
      system.languageCode == 'pt' ? supported.first : supported.last;
}
