import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/constants/keys/storage_keys.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/folders/folders_bloc.dart';
import 'package:mac_clean/core/folders/folders_store.dart';
import 'package:mac_clean/core/storage/prefs/preferences_storage.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:mocktail/mocktail.dart';

class MockPreferencesStorage extends Mock implements PreferencesStorage {}

class MockSystemGateway extends Mock implements SystemGateway {}

void main() {
  late MockPreferencesStorage prefs;
  late MockSystemGateway system;
  late FoldersStore store;

  setUp(() {
    prefs = MockPreferencesStorage();
    system = MockSystemGateway();
    when(() => prefs.getString(any())).thenReturn(null);
    when(() => prefs.getString(StorageKeys.protectedFolders))
        .thenReturn('/Users/ana/Keep\nnot a path\n');
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
    store = FoldersStore(prefs);
  });

  test('restores valid paths only', () {
    expect(store.protected, ['/Users/ana/Keep']);
    expect(store.projects, isEmpty);
  });

  test('the path guard sees a folder protected later', () async {
    final guard = PathGuard(
      home: '/Users/ana',
      protectedPaths: store.protected,
    );
    expect(guard.canRemove('/Users/ana/Library/Caches/x'), isTrue);
    await store.setProtected(['/Users/ana/Library/Caches/x']);
    expect(guard.canRemove('/Users/ana/Library/Caches/x'), isFalse);
  });

  blocTest<FoldersBloc, FoldersState>(
    'adds the picked folder once',
    setUp: () =>
        when(system.pickFolder).thenAnswer((_) async => '/Users/ana/P'),
    build: () => FoldersBloc(store, system),
    act: (b) async {
      b.add(const FolderAddRequested(FolderList.projects));
      await Future<void>.delayed(Duration.zero);
      b.add(const FolderAddRequested(FolderList.projects));
    },
    expect: () => const [
      FoldersState(protected: ['/Users/ana/Keep'], projects: ['/Users/ana/P']),
    ],
    verify: (_) => verify(
      () => prefs.setString(StorageKeys.projectFolders, '/Users/ana/P'),
    ).called(1),
  );

  blocTest<FoldersBloc, FoldersState>(
    'cancelling or failing the picker changes nothing',
    setUp: () {
      final answers = [null, const StorageException('x')];
      when(system.pickFolder).thenAnswer((_) async {
        final answer = answers.removeAt(0);
        if (answer != null) throw answer;
        return null;
      });
    },
    build: () => FoldersBloc(store, system),
    act: (b) => b
      ..add(const FolderAddRequested(FolderList.protected))
      ..add(const FolderAddRequested(FolderList.protected)),
    expect: () => isEmpty,
  );

  blocTest<FoldersBloc, FoldersState>(
    'removes a folder',
    build: () => FoldersBloc(store, system),
    act: (b) =>
        b.add(const FolderRemoved(FolderList.protected, '/Users/ana/Keep')),
    expect: () => const [FoldersState()],
  );
}
