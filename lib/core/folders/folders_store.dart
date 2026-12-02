import 'dart:collection';

import '../constants/keys/storage_keys.dart';
import '../storage/prefs/preferences_storage.dart';

/// Folders the user chose, kept between runs. One path per line: a damaged
/// value can never silently drop the protection of the others.
class FoldersStore {
  FoldersStore(this._prefs)
    : _protected = _read(_prefs, StorageKeys.protectedFolders),
      _projects = _read(_prefs, StorageKeys.projectFolders);

  final PreferencesStorage _prefs;
  final List<String> _protected;
  final List<String> _projects;

  /// Never scanned nor removed (RF30). A live view: the path guard holds it.
  late final List<String> protected = UnmodifiableListView(_protected);

  /// Where projects are searched (RF-DEV02).
  late final List<String> projects = UnmodifiableListView(_projects);

  Future<void> setProtected(List<String> paths) =>
      _write(_protected, paths, StorageKeys.protectedFolders);

  Future<void> setProjects(List<String> paths) =>
      _write(_projects, paths, StorageKeys.projectFolders);

  Future<void> _write(List<String> list, List<String> paths, String key) {
    final copy = [...paths];
    list
      ..clear()
      ..addAll(copy);
    return _prefs.setString(key, copy.join('\n'));
  }

  static List<String> _read(PreferencesStorage prefs, String key) => [
    for (final line in (prefs.getString(key) ?? '').split('\n'))
      if (line.startsWith('/')) line,
  ];
}
