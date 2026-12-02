import 'package:equatable/equatable.dart';

import 'clean_category.dart';
import '../../../../core/utils/risk_level.dart';

/// Declarative description of where removable data lives (RNF20).
final class CleanRule extends Equatable {
  const CleanRule({
    required this.id,
    required this.category,
    required this.risk,
    required this.reasons,
    required this.paths,
    this.excludes = const [],
    this.closeApps = const [],
    this.closeProcesses = const [],
  });

  final String id;
  final CleanCategory category;
  final RiskLevel risk;

  /// Why the item is listed, by language code.
  final Map<String, String> reasons;

  /// Home-relative patterns (`~/…`); `*` matches inside one path segment.
  final List<String> paths;

  /// Last-segment patterns that are skipped.
  final List<String> excludes;

  /// Bundle ids that must be closed before removing the items.
  final List<String> closeApps;

  /// Background processes that must have ended, like the Gradle daemon.
  final List<String> closeProcesses;

  @override
  List<Object?> get props => [
    id,
    category,
    risk,
    reasons,
    paths,
    excludes,
    closeApps,
    closeProcesses,
  ];
}
