import '../../../../core/constants/keys/storage_keys.dart';
import '../../../../core/storage/prefs/preferences_storage.dart';
import '../../domain/entities/clean_category.dart';
import '../../domain/repositories/scan_preferences.dart';

final class ScanPreferencesImpl implements ScanPreferences {
  const ScanPreferencesImpl(this._prefs);

  final PreferencesStorage _prefs;

  @override
  Set<CleanCategory> get disabled {
    final names = (_prefs.getString(StorageKeys.disabledCategories) ?? '')
        .split(',');
    return {
      for (final category in CleanCategory.values)
        if (names.contains(category.name)) category,
    };
  }

  @override
  Future<void> setDisabled(Set<CleanCategory> categories) => _prefs.setString(
    StorageKeys.disabledCategories,
    categories.map((c) => c.name).join(','),
  );
}
