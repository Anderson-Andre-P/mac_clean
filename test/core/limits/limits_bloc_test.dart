import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/limits/limits_bloc.dart';
import 'package:mac_clean/core/limits/limits_store.dart';
import 'package:mac_clean/core/storage/prefs/preferences_storage.dart';

class _MemoryStorage implements PreferencesStorage {
  final values = <String, String>{};

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

void main() {
  late _MemoryStorage prefs;
  setUp(() => prefs = _MemoryStorage());

  test('a damaged value counts as the default', () {
    prefs.values[StorageKeys.idleDays] = '0';
    prefs.values[StorageKeys.largeMegabytes] = 'x';
    final store = LimitsStore(prefs);
    expect(store.idleDays, 30);
    expect(store.largeMegabytes, 500);
  });

  blocTest<LimitsBloc, LimitsState>(
    'keeps the choices',
    build: () => LimitsBloc(LimitsStore(prefs)),
    act: (b) => b
      ..add(const IdleDaysChanged(60))
      ..add(const LargeFileChanged(100))
      ..add(const OldDownloadChanged(180)),
    wait: const Duration(milliseconds: 10),
    verify: (b) {
      expect(
        b.state,
        const LimitsState(
          idleDays: 60,
          largeMegabytes: 100,
          oldDownloadDays: 180,
        ),
      );
      expect(LimitsStore(prefs).idleDays, 60);
    },
  );
}
