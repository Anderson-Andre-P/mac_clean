import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/l10n/language/language_bloc.dart';
import 'package:mac_clean/core/storage/prefs/preferences_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockPreferencesStorage extends Mock implements PreferencesStorage {}

void main() {
  late MockPreferencesStorage prefs;

  setUp(() {
    prefs = MockPreferencesStorage();
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
  });

  test('follows macOS until told otherwise, and ignores the unknown', () {
    for (final (saved, expected) in [
      (null, AppLanguage.system),
      ('klingon', AppLanguage.system),
      ('english', AppLanguage.english),
    ]) {
      when(() => prefs.getString(any())).thenReturn(saved);
      expect(LanguageBloc(prefs).state, expected);
    }
  });

  blocTest<LanguageBloc, AppLanguage>(
    'keeps the choice',
    setUp: () => when(() => prefs.getString(any())).thenReturn(null),
    build: () => LanguageBloc(prefs),
    act: (b) => b.add(const LanguageChanged(AppLanguage.english)),
    expect: () => [AppLanguage.english],
    verify: (_) =>
        verify(() => prefs.setString(StorageKeys.language, 'english'))
            .called(1),
  );
}
