import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/features/space_map/application/space_map_bloc.dart';
import 'package:mac_clean/features/space_map/domain/entities/space_entry.dart';
import 'package:mac_clean/features/space_map/domain/repositories/space_repository.dart';
import 'package:mac_clean/features/space_map/domain/usecases/list_space.dart';
import 'package:mac_clean/features/space_map/domain/usecases/measure_space.dart';
import 'package:mocktail/mocktail.dart';

class MockSpaceRepository extends Mock implements SpaceRepository {}

void main() {
  late MockSpaceRepository repository;
  const a = SpaceEntry(path: '/h/a', isFolder: true);
  const b = SpaceEntry(path: '/h/b', isFolder: true);

  setUpAll(() => registerFallbackValue(a));
  setUp(() {
    repository = MockSpaceRepository();
    when(() => repository.root).thenReturn('/h');
    when(() => repository.list('/h')).thenAnswer((_) async => [a, b]);
    when(() => repository.list('/h/b')).thenAnswer((_) async => []);
    when(() => repository.measure(any(), any())).thenAnswer((call) async {
      final entry = call.positionalArguments.first as SpaceEntry;
      return SpaceEntry(
        path: entry.path,
        isFolder: true,
        sizeBytes: entry == b ? 9 : 1,
      );
    });
  });

  SpaceMapBloc build() => SpaceMapBloc(
    list: ListSpace(repository),
    measure: MeasureSpace(repository),
  );
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  blocTest<SpaceMapBloc, SpaceMapState>(
    'measures the home, largest first',
    build: build,
    act: (bloc) => bloc.add(const SpaceMapOpened()),
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.status, SpaceMapStatus.ready);
      expect(bloc.state.entries.map((e) => e.path), ['/h/b', '/h/a']);
      expect(bloc.state.totalBytes, 10);
    },
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'goes into a folder and back',
    build: build,
    act: (bloc) async {
      bloc.add(const SpaceMapOpened());
      await settle();
      bloc.add(const SpaceMapOpened('/h/b'));
      await settle();
      expect(bloc.state.trail, ['/h', '/h/b']);
      bloc.add(const SpaceMapClosed());
      await settle();
    },
    verify: (bloc) => expect(bloc.state.trail, ['/h']),
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'a folder that cannot be opened still lets the user go back',
    setUp: () =>
        when(() => repository.list('/h/a'))
            .thenThrow(const StorageException('x')),
    build: build,
    act: (bloc) async {
      bloc.add(const SpaceMapOpened());
      await settle();
      bloc.add(const SpaceMapOpened('/h/a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.status, SpaceMapStatus.failure);
      expect(bloc.state.trail, ['/h', '/h/a']);
    },
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'an entry that fails to measure is partial',
    setUp: () =>
        when(() => repository.measure(a, any()))
            .thenThrow(const StorageException('x')),
    build: build,
    act: (bloc) => bloc.add(const SpaceMapOpened()),
    wait: const Duration(milliseconds: 20),
    verify: (bloc) => expect(bloc.state.entries.last.partial, isTrue),
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'the folder left behind stops measuring',
    setUp: () =>
        when(() => repository.measure(a, any())).thenAnswer((call) async {
          final stop = call.positionalArguments.last as bool Function();
          while (!stop()) {
            await Future<void>.delayed(Duration.zero);
          }
          return a;
        }),
    build: build,
    act: (bloc) async {
      bloc.add(const SpaceMapOpened());
      await settle();
      bloc.add(const SpaceMapOpened('/h/b'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.trail.last, '/h/b');
      expect(bloc.state.entries, isEmpty);
    },
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'stopping keeps what was measured',
    setUp: () =>
        when(() => repository.measure(b, any())).thenAnswer((call) async {
          final stop = call.positionalArguments.last as bool Function();
          while (!stop()) {
            await Future<void>.delayed(Duration.zero);
          }
          return b;
        }),
    build: build,
    act: (bloc) async {
      bloc.add(const SpaceMapOpened());
      await settle();
      bloc.add(const SpaceMapCancelled());
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.status, SpaceMapStatus.ready);
      expect(bloc.state.measuredCount, 1);
      expect(bloc.state.entries, hasLength(2));
    },
  );

  blocTest<SpaceMapBloc, SpaceMapState>(
    'searches by name, and a new folder clears it',
    build: build,
    act: (bloc) async {
      bloc.add(const SpaceMapOpened());
      await settle();
      bloc.add(const SpaceMapQueryChanged('B'));
      await settle();
      expect(bloc.state.visibleEntries.map((e) => e.path), ['/h/b']);
      bloc.add(const SpaceMapOpened('/h/b'));
      await settle();
    },
    verify: (bloc) => expect(bloc.state.query, isEmpty),
  );
}
