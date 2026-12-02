import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/dev_mode/dev_mode_bloc.dart';
import 'package:mac_clean/core/storage/prefs/preferences_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockPreferencesStorage extends Mock implements PreferencesStorage {}

void main() {
  late MockPreferencesStorage prefs;

  setUp(() {
    prefs = MockPreferencesStorage();
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
  });

  test('is off by default', () {
    expect(DevModeBloc(prefs).state.enabled, isFalse);
  });

  for (final (saved, enabled) in [
    (null, false),
    ('off', false),
    ('on', true),
  ]) {
    blocTest<DevModeBloc, DevModeState>(
      'restores $saved',
      setUp: () => when(() => prefs.getString(any())).thenReturn(saved),
      build: () => DevModeBloc(prefs),
      act: (b) => b.add(const DevModeStarted()),
      expect: () => [DevModeState(enabled: enabled)],
    );
  }

  blocTest<DevModeBloc, DevModeState>(
    'saves the choice',
    build: () => DevModeBloc(prefs),
    act: (b) => b.add(const DevModeChanged(enabled: true)),
    expect: () => const [DevModeState(enabled: true)],
    verify: (_) =>
        verify(() => prefs.setString(StorageKeys.devMode, 'on')).called(1),
  );
}
