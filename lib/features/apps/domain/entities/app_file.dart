import 'package:equatable/equatable.dart';

import '../../../../core/utils/risk_level.dart';

enum AppFileKind { app, cache, logs, savedState, preferences, data }

/// Something on disk that belongs to an app.
final class AppFile extends Equatable {
  const AppFile({
    required this.path,
    required this.kind,
    required this.risk,
    required this.sizeBytes,
  });

  final String path;
  final AppFileKind kind;
  final RiskLevel risk;
  final int sizeBytes;

  bool get isSelectable => risk != RiskLevel.red;

  /// The app was chosen by the user; leftovers only when recreated anyway.
  bool get isPreselected =>
      isSelectable && (kind == AppFileKind.app || risk == RiskLevel.green);

  @override
  List<Object?> get props => [path, kind, risk, sizeBytes];
}
