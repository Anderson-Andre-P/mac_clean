import 'dart:io';

import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/features/cleanup/data/models/clean_rule_model.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _json({Object? paths, Object? risk = 'green'}) => {
  'id': 'a',
  'category': 'logs',
  'risk': risk,
  'reasons': <String, Object?>{'pt': 'x'},
  'paths': paths ?? ['~/Library/Logs/*'],
};

void main() {
  test('the shipped file parses completely, with both languages', () {
    final source = File('assets/rules/cleanup_rules.json').readAsStringSync();
    final rules = CleanRuleModel.parseAll(source);
    expect(rules, hasLength('"id"'.allMatches(source).length));
    for (final rule in rules) {
      expect(rule.reasons.keys, containsAll(['pt', 'en']), reason: rule.id);
    }
  });

  test('every shipped path is one the guard can accept', () {
    final source = File('assets/rules/cleanup_rules.json').readAsStringSync();
    const guard = PathGuard(home: '/Users/ana');
    for (final rule in CleanRuleModel.parseAll(source)) {
      for (final path in rule.paths) {
        final sample = path.replaceFirst('~', '/Users/ana');
        expect(guard.canRemove(sample.replaceAll('*', 'x')), isTrue);
      }
    }
  });

  test('drops rules with unsafe or malformed fields', () {
    for (final bad in <Object?>[
      _json(paths: ['/System/a']),
      _json(paths: ['~/../a/b']),
      _json(paths: ['~/*/a']),
      _json(paths: ['~/Documents']),
      _json(paths: <String>[]),
      _json(paths: [1]),
      _json(risk: 'blue'),
      {
        ..._json(),
        'closeProcesses': ['a b;c'],
      },
      'text',
    ]) {
      expect(CleanRuleModel.fromJson(bad), isNull, reason: '$bad');
    }
  });

  test('throws only when the whole file is unusable', () {
    expect(
      () => CleanRuleModel.parseAll('nope'),
      throwsA(isA<StorageException>()),
    );
    expect(
      () => CleanRuleModel.parseAll('[]'),
      throwsA(isA<StorageException>()),
    );
    expect(CleanRuleModel.parseAll('{"rules":["bad"]}'), isEmpty);
  });
}
