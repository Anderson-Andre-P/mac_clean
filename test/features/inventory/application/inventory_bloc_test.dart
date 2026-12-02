import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';
import 'package:mac_clean/features/inventory/application/inventory_bloc.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_kind.dart';
import 'package:mac_clean/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:mac_clean/features/inventory/domain/usecases/remove_inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/usecases/search_inventory.dart';
import 'package:mocktail/mocktail.dart';

class MockSearchInventory extends Mock implements SearchInventory {}

class MockRemoveInventoryItem extends Mock implements RemoveInventoryItem {}

InventoryItem _copy(String path, List<String> twins) => InventoryItem(
  paths: [path],
  type: InventoryType.duplicate,
  group: 'g',
  sizeBytes: 1,
  risk: RiskLevel.amber,
  twins: twins,
);

const _data = InventoryItem(
  paths: ['/h/userdata-qemu.img'],
  type: InventoryType.emulatorData,
  group: 'Pixel',
  sizeBytes: 1,
  risk: RiskLevel.amber,
);

void main() {
  late MockSearchInventory search;
  late MockRemoveInventoryItem remove;
  final a = _copy('/h/a', const ['/h/b', '/h/c']);
  final b = _copy('/h/b', const ['/h/a', '/h/c']);
  final inside = _copy('/h/a/x', const []);

  setUpAll(() {
    registerFallbackValue(
      SearchInventoryParams(InventoryKind.projects, SearchCancellation()),
    );
    registerFallbackValue(a);
  });
  setUp(() {
    search = MockSearchInventory();
    remove = MockRemoveInventoryItem();
  });

  InventoryBloc build() => InventoryBloc(
    search: search,
    remove: remove,
    kind: InventoryKind.duplicates,
  );
  InventoryState ready(List<InventoryItem> items) => InventoryState(
    kind: InventoryKind.duplicates,
    status: InventoryStatus.ready,
    items: items,
  );

  blocTest<InventoryBloc, InventoryState>(
    'searches its own kind',
    setUp: () =>
        when(() => search(any())).thenAnswer((_) async => Success([a])),
    build: build,
    act: (bloc) => bloc.add(const InventorySearchRequested()),
    expect: () => [
      const InventoryState(
        kind: InventoryKind.duplicates,
        status: InventoryStatus.searching,
      ),
      ready([a]),
    ],
  );

  blocTest<InventoryBloc, InventoryState>(
    'a cancelled search ends idle and is told to stop',
    setUp: () => when(() => search(any())).thenAnswer((call) async {
      final p = call.positionalArguments.single as SearchInventoryParams;
      while (!p.cancellation.isCancelled) {
        await Future<void>.delayed(Duration.zero);
      }
      return Success([a]);
    }),
    build: build,
    act: (bloc) async {
      bloc.add(const InventorySearchRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const InventorySearchCancelled());
    },
    skip: 1,
    expect: () => const [InventoryState(kind: InventoryKind.duplicates)],
  );

  blocTest<InventoryBloc, InventoryState>(
    'a moved item leaves the list, and its copies forget it',
    setUp: () =>
        when(() => remove(any()))
            .thenAnswer((_) async => const Success<SkipReason?>(null)),
    build: build,
    seed: () => ready([a, b, inside]),
    act: (bloc) => bloc.add(InventoryItemConfirmed(a)),
    skip: 1,
    expect: () => [
      ready([
        b.withTwins(const ['/h/c']),
      ]).copyWith(notice: InventoryNotice(1, a)),
    ],
  );

  blocTest<InventoryBloc, InventoryState>(
    'the last copy is no longer offered',
    setUp: () =>
        when(() => remove(any()))
            .thenAnswer((_) async => const Success<SkipReason?>(null)),
    build: build,
    seed: () => ready([
      a,
      _copy('/h/b', const ['/h/a']),
    ]),
    act: (bloc) => bloc.add(InventoryItemConfirmed(a)),
    verify: (bloc) => expect(bloc.state.items, isEmpty),
  );

  blocTest<InventoryBloc, InventoryState>(
    'a skipped item stays, with the reason',
    setUp: () => when(
      () => remove(any()),
    ).thenAnswer((_) async => const Success<SkipReason?>(SkipReason.blocked)),
    build: build,
    seed: () => ready([a]),
    act: (bloc) => bloc.add(InventoryItemConfirmed(a)),
    skip: 1,
    expect: () => [
      ready([a])
          .copyWith(notice: InventoryNotice(1, a, skipped: SkipReason.blocked)),
    ],
  );

  blocTest<InventoryBloc, InventoryState>(
    'one removal at a time, and only of listed items',
    setUp: () => when(() => remove(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return const Success<SkipReason?>(null);
    }),
    build: build,
    seed: () => ready([a, b]),
    act: (bloc) => bloc
      ..add(InventoryItemConfirmed(inside))
      ..add(InventoryItemConfirmed(a))
      ..add(InventoryItemConfirmed(b)),
    wait: const Duration(milliseconds: 30),
    verify: (_) => verify(() => remove(any())).called(1),
  );

  blocTest<InventoryBloc, InventoryState>(
    'an emulator is measured again after a removal',
    setUp: () {
      when(() => remove(any()))
          .thenAnswer((_) async => const Success<SkipReason?>(null));
      when(() => search(any())).thenAnswer((_) async => const Success([]));
    },
    build: build,
    seed: () => ready(const [_data]),
    act: (bloc) => bloc.add(const InventoryItemConfirmed(_data)),
    wait: const Duration(milliseconds: 10),
    verify: (_) => verify(() => search(any())).called(1),
  );
}
