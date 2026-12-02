import '../entities/clean_category.dart';

/// Categories the user turned off.
abstract interface class ScanPreferences {
  Set<CleanCategory> get disabled;

  Future<void> setDisabled(Set<CleanCategory> categories);
}
