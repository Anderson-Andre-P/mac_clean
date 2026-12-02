import '../constants/keys/storage_keys.dart';
import '../storage/prefs/preferences_storage.dart';

/// Keeps the limits; a value that is not an option counts as the default.
class LimitsStore {
  const LimitsStore(this._prefs);

  static const idleOptions = [15, 30, 60, 90];
  static const largeOptions = [100, 250, 500, 1000];
  static const downloadOptions = [30, 90, 180, 365];
  static const _defaultDownload = 90;
  static const _defaultIdle = 30;
  static const _defaultLarge = 500;

  final PreferencesStorage _prefs;

  /// Days without changes after which a project is idle.
  int get idleDays => _read(StorageKeys.idleDays, idleOptions, _defaultIdle);

  /// Size from which a file is large.
  int get largeMegabytes =>
      _read(StorageKeys.largeMegabytes, largeOptions, _defaultLarge);

  /// Days after which a download is old.
  int get oldDownloadDays =>
      _read(StorageKeys.oldDownloadDays, downloadOptions, _defaultDownload);

  Future<void> setOldDownloadDays(int days) =>
      _prefs.setString(StorageKeys.oldDownloadDays, '$days');

  Future<void> setIdleDays(int days) =>
      _prefs.setString(StorageKeys.idleDays, '$days');

  Future<void> setLargeMegabytes(int megabytes) =>
      _prefs.setString(StorageKeys.largeMegabytes, '$megabytes');

  int _read(String key, List<int> options, int fallback) {
    final value = int.tryParse(_prefs.getString(key) ?? '');
    return options.contains(value) ? value! : fallback;
  }
}
