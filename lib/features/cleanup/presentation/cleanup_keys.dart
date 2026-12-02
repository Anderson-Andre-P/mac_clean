import 'package:flutter/widgets.dart';

import '../domain/entities/clean_category.dart';
import '../domain/entities/clean_item.dart';

/// Keys the widget tests use.
abstract final class CleanupKeys {
  static const scan = ValueKey('cleanup-scan');
  static const cancel = ValueKey('cleanup-cancel');
  static const cleanSelected = ValueKey('cleanup-clean-selected');
  static const cleanAll = ValueKey('cleanup-clean-all');
  static Key cleanCategory(CleanCategory c) =>
      ValueKey('cleanup-clean-${c.name}');
  static Key enable(CleanCategory c) => ValueKey('cleanup-enable-${c.name}');
  static Key expand(CleanCategory c) => ValueKey('cleanup-expand-${c.name}');
  static Key check(CleanCategory c) => ValueKey('cleanup-check-${c.name}');
  static Key checkItem(CleanItem i) => ValueKey('cleanup-check-${i.path}');
  static Key cleanItem(CleanItem i) => ValueKey('cleanup-clean-${i.path}');
}
