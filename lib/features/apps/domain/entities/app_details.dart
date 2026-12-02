import 'package:equatable/equatable.dart';

import '../../../../core/utils/risk_level.dart';
import 'app_file.dart';

final class AppDetails extends Equatable {
  const AppDetails(this.files);

  final List<AppFile> files;

  /// What "clear cache" moves.
  List<AppFile> get caches => [
    for (final f in files)
      if (f.kind == AppFileKind.cache && f.risk == RiskLevel.green) f,
  ];

  int get appBytes => _sum(files.where((f) => f.kind == AppFileKind.app));

  int get otherBytes => _sum(files.where((f) => f.kind != AppFileKind.app));

  int get totalBytes => appBytes + otherBytes;

  static int _sum(Iterable<AppFile> files) =>
      files.fold(0, (sum, f) => sum + f.sizeBytes);

  @override
  List<Object?> get props => [files];
}
