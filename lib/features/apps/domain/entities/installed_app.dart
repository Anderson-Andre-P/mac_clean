import 'package:equatable/equatable.dart';

final class InstalledApp extends Equatable {
  const InstalledApp({
    required this.path,
    required this.bundleId,
    required this.name,
    required this.canUninstall,
    this.lastUsed,
  });

  final String path;
  final String bundleId;
  final String name;

  /// False for what comes with macOS and for Mac Clean itself.
  final bool canUninstall;

  /// Unknown when macOS has no record.
  final DateTime? lastUsed;

  @override
  List<Object?> get props => [path, bundleId, name, canUninstall, lastUsed];
}
