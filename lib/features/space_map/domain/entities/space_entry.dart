import 'package:equatable/equatable.dart';

/// A file or folder of the map. [sizeBytes] is `null` until measured.
final class SpaceEntry extends Equatable {
  const SpaceEntry({
    required this.path,
    required this.isFolder,
    this.sizeBytes,
    this.partial = false,
  });

  final String path;
  final bool isFolder;
  final int? sizeBytes;

  /// Something inside could not be read.
  final bool partial;

  String get name => path.split('/').last;

  @override
  List<Object?> get props => [path, isFolder, sizeBytes, partial];
}
