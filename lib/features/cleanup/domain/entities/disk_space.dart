import 'package:equatable/equatable.dart';

final class DiskSpace extends Equatable {
  const DiskSpace({required this.totalBytes, required this.freeBytes});

  final int totalBytes;
  final int freeBytes;

  int get usedBytes => totalBytes - freeBytes;

  double get usedShare => totalBytes <= 0 ? 0 : usedBytes / totalBytes;

  @override
  List<Object?> get props => [totalBytes, freeBytes];
}
