import 'dart:convert';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/clean_category.dart';
import '../../domain/entities/clean_rule.dart';
import '../../../../core/utils/risk_level.dart';

/// Reads the declarative rules file. A malformed rule is dropped (it removes
/// nothing); only an unusable file throws.
abstract final class CleanRuleModel {
  static List<CleanRule> parseAll(String source) {
    try {
      if (jsonDecode(source) case {'rules': final List<Object?> rules}) {
        return rules.map(fromJson).nonNulls.toList();
      }
    } on FormatException catch (error) {
      throw StorageException('Invalid rules file', cause: error);
    }
    throw const StorageException('Invalid rules file');
  }

  static CleanRule? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final category = _byName(CleanCategory.values, json['category']);
    final risk = _byName(RiskLevel.values, json['risk']);
    final paths = _strings(json['paths']);
    final excludes = _strings(json['excludes'] ?? const <Object?>[]);
    final closeApps = _strings(json['closeApps'] ?? const <Object?>[]);
    final closeProcesses = _strings(
      json['closeProcesses'] ?? const <Object?>[],
    );
    final reasons = json['reasons'];
    if (id is! String || category == null || risk == null) return null;
    if (paths == null || paths.isEmpty || !paths.every(_isValid)) return null;
    if (excludes == null || closeApps == null) return null;
    if (closeProcesses == null) return null;
    if (!closeProcesses.every(_processName.hasMatch)) return null;
    if (reasons is! Map<String, Object?>) return null;
    return CleanRule(
      id: id,
      category: category,
      risk: risk,
      paths: paths,
      excludes: excludes,
      closeApps: closeApps,
      closeProcesses: closeProcesses,
      reasons: {
        for (final MapEntry(:key, :value) in reasons.entries)
          if (value is String) key: value,
      },
    );
  }

  /// Plain names: they become a process search pattern.
  static final _processName = RegExp(r'^[A-Za-z][A-Za-z-]*$');

  /// `~/a/b` at least two levels deep, no traversal, no `*` as first segment.
  static bool _isValid(String path) {
    if (!path.startsWith('~/')) return false;
    final segments = path.substring(2).split('/');
    return segments.length >= 2 &&
        !segments.first.contains('*') &&
        segments.every((s) => s.isNotEmpty && s != '.' && s != '..');
  }

  static T? _byName<T extends Enum>(List<T> values, Object? name) =>
      values.where((v) => v.name == name).firstOrNull;

  static List<String>? _strings(Object? value) =>
      value is List<Object?> && value.every((v) => v is String)
      ? value.cast<String>()
      : null;
}
