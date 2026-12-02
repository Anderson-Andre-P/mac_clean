import 'package:equatable/equatable.dart';

import 'clean_rule.dart';
import '../../../../core/utils/risk_level.dart';

/// Something found on disk that matches a [CleanRule].
final class CleanItem extends Equatable {
  const CleanItem({
    required this.path,
    required this.sizeBytes,
    required this.rule,
  });

  final String path;
  final int sizeBytes;
  final CleanRule rule;

  String get name => path.split('/').last;

  bool get isPreselected => rule.risk == RiskLevel.green;

  bool get isSelectable => rule.risk != RiskLevel.red;

  @override
  List<Object?> get props => [path, sizeBytes, rule];
}
