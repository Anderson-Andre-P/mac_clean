import '../entities/space_entry.dart';

/// Read-only view of the user's folder.
abstract interface class SpaceRepository {
  String get root;

  /// What [folder] directly holds, not measured.
  Future<List<SpaceEntry>> list(String folder);

  Future<SpaceEntry> measure(SpaceEntry entry, bool Function() shouldStop);
}
