import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/finder/finder_bloc.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mocktail/mocktail.dart';

class MockSystemGateway extends Mock implements SystemGateway {}

void main() {
  late MockSystemGateway system;
  setUp(() => system = MockSystemGateway());

  blocTest<FinderBloc, int>(
    'reveals the path',
    setUp: () =>
        when(() => system.revealInFinder(any())).thenAnswer((_) async {}),
    build: () => FinderBloc(system),
    act: (b) => b.add(const FinderRevealed('/a')),
    expect: () => isEmpty,
    verify: (_) => verify(() => system.revealInFinder('/a')).called(1),
  );

  blocTest<FinderBloc, int>(
    'a missing file does not throw',
    setUp: () =>
        when(() => system.revealInFinder(any()))
            .thenThrow(const StorageException('x')),
    build: () => FinderBloc(system),
    act: (b) => b.add(const FinderRevealed('/a')),
    expect: () => [1],
  );

  blocTest<FinderBloc, int>(
    'previews the path',
    setUp: () => when(() => system.quickLook(any())).thenAnswer((_) async {}),
    build: () => FinderBloc(system),
    act: (b) => b.add(const FinderPreviewed('/a')),
    expect: () => isEmpty,
    verify: (_) => verify(() => system.quickLook('/a')).called(1),
  );
}
