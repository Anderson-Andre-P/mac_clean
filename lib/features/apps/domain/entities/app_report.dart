import 'package:equatable/equatable.dart';

import '../../../../core/utils/skip_reason.dart';
import 'app_file.dart';

export '../../../../core/utils/skip_reason.dart';

final class AppReport extends Equatable {
  const AppReport({required this.moved, required this.skipped});

  final List<AppFile> moved;
  final List<(AppFile, SkipReason)> skipped;

  int get movedBytes => moved.fold(0, (sum, f) => sum + f.sizeBytes);

  bool get removedApp => moved.any((f) => f.kind == AppFileKind.app);

  @override
  List<Object?> get props => [moved, skipped];
}
