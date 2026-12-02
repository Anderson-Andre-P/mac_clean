import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/l10n/l10n.dart';
import 'package:mac_clean/core/utils/byte_size.dart';

void main() {
  tearDown(() => L10n.use(L10n.supported.first));

  Map<String, Object?> arb(String language) =>
      jsonDecode(File('lib/core/l10n/arb/app_$language.arb').readAsStringSync())
          as Map<String, Object?>;

  test('both languages have the same texts and placeholders', () {
    final pt = arb('pt')..removeWhere((key, _) => key.startsWith('@'));
    final en = arb('en')..removeWhere((key, _) => key.startsWith('@'));
    expect(en.keys, unorderedEquals(pt.keys));
    Set<String?> holders(Object? text) => {
      for (final m in RegExp(r'\{(\w+)\}').allMatches('$text')) m[1],
    };
    for (final key in pt.keys) {
      expect(en[key], isNotEmpty, reason: key);
      expect(holders(en[key]), holders(pt[key]), reason: key);
    }
  });

  test('Portuguese for Portuguese speakers, English for the rest', () {
    for (final (system, expected) in [
      (const Locale('pt', 'PT'), 'pt'),
      (const Locale('en', 'GB'), 'en'),
      (const Locale('de'), 'en'),
    ]) {
      expect(L10n.resolve(system).languageCode, expected);
    }
  });

  test('sizes follow the language', () {
    expect(formatBytes(1500000000), '1,5 GB');
    L10n.use(const Locale('en'));
    expect(formatBytes(1500000000), '1.5 GB');
    expect(formatBytes(2000000000), '2 GB');
  });
}
