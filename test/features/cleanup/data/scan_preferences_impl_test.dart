import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/storage/prefs/preferences_storage.dart';
import 'package:mac_clean/features/cleanup/data/repositories/scan_preferences_impl.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_category.dart';
import 'package:mocktail/mocktail.dart';

class MockPreferencesStorage extends Mock implements PreferencesStorage {}

void main() {
  late MockPreferencesStorage prefs;
  setUp(() => prefs = MockPreferencesStorage());

  test('ignores unknown names', () {
    when(() => prefs.getString(any())).thenReturn('logs,gone');
    expect(ScanPreferencesImpl(prefs).disabled, {CleanCategory.logs});
    when(() => prefs.getString(any())).thenReturn(null);
    expect(ScanPreferencesImpl(prefs).disabled, isEmpty);
  });

  test('saves the names', () async {
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
    await ScanPreferencesImpl(prefs).setDisabled({CleanCategory.logs});
    verify(() => prefs.setString(any(), 'logs')).called(1);
  });
}
