import '../entities/disk_part.dart';

abstract interface class DiskUsageRepository {
  /// Bytes [part] takes. Never changes the disk.
  Future<int> measure(DiskPart part);
}
