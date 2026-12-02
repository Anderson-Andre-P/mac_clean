import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/core/usecase/usecase.dart';
import 'package:mac_clean/features/cleanup/application/cleanup_bloc.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_category.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_item.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_report.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_rule.dart';
import 'package:mac_clean/features/cleanup/domain/entities/disk_space.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/cleanup/domain/entities/scan_result.dart';
import 'package:mac_clean/features/cleanup/domain/repositories/cleanup_repository.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/clean_items.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/get_disabled_categories.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/get_disk_space.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/set_disabled_categories.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/open_trash.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/scan_disk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScanDisk extends Mock implements ScanDisk {}

class MockCleanItems extends Mock implements CleanItems {}

class MockGetDiskSpace extends Mock implements GetDiskSpace {}

class MockGetDisabledCategories extends Mock implements GetDisabledCategories {}

class MockSetDisabledCategories extends Mock implements SetDisabledCategories {}

class MockOpenTrash extends Mock implements OpenTrash {}

CleanItem _item(
  String name, {
  int size = 10,
  RiskLevel risk = RiskLevel.green,
  CleanCategory category = CleanCategory.appCaches,
}) => CleanItem(
  path: '/Users/ana/Library/Caches/$name',
  sizeBytes: size,
  rule: CleanRule(
    id: name,
    category: category,
    risk: risk,
    reasons: const {},
    paths: const [],
  ),
);

void main() {
  const disk = DiskSpace(totalBytes: 100, freeBytes: 40);
  final a = _item('a');
  final big = _item('big', size: 50);
  final amber = _item('amber', risk: RiskLevel.amber);
  final red = _item('red', risk: RiskLevel.red);
  final log = _item('log', category: CleanCategory.logs);
  late MockScanDisk scan;
  late MockCleanItems clean;
  late MockGetDiskSpace getDisk;
  late MockOpenTrash openTrash;
  late MockGetDisabledCategories getDisabled;
  late MockSetDisabledCategories setDisabled;

  setUpAll(() {
    registerFallbackValue(
      ScanParams(categories: const {}, cancellation: ScanCancellation()),
    );
    registerFallbackValue(const NoParams());
    registerFallbackValue(<CleanCategory>{});
  });

  setUp(() {
    scan = MockScanDisk();
    clean = MockCleanItems();
    getDisk = MockGetDiskSpace();
    openTrash = MockOpenTrash();
    getDisabled = MockGetDisabledCategories();
    setDisabled = MockSetDisabledCategories();
    when(() => getDisabled(any())).thenAnswer((_) async => const Success({}));
    when(() => setDisabled(any())).thenAnswer((_) async => const Success(null));
    when(() => getDisk(any())).thenAnswer((_) async => const Success(disk));
    when(() => openTrash(any())).thenAnswer((_) async => const Success(null));
  });

  CleanupBloc build() => CleanupBloc(
    scanDisk: scan,
    cleanItems: clean,
    getDiskSpace: getDisk,
    openTrash: openTrash,
    getDisabled: getDisabled,
    setDisabled: setDisabled,
  );

  CleanupState review(List<CleanItem> items, Set<CleanItem> selected) =>
      CleanupState(
        status: CleanupStatus.review,
        items: items,
        selected: {for (final i in selected) i.path},
      );

  group('started', () {
    blocTest<CleanupBloc, CleanupState>(
      'reads the disk',
      build: build,
      act: (b) => b.add(const CleanupStarted()),
      expect: () => [const CleanupState(disk: disk)],
    );
  });

  group('scan', () {
    blocTest<CleanupBloc, CleanupState>(
      'sorts by size and preselects only green items',
      setUp: () => when(() => scan(any())).thenAnswer(
        (_) async =>
            Success(ScanResult(items: [a, big, amber], unreadable: const [])),
      ),
      build: build,
      act: (b) => b.add(const CleanupScanRequested()),
      expect: () => [
        const CleanupState(status: CleanupStatus.scanning),
        review([big, a, amber], {a, big}),
      ],
    );

    blocTest<CleanupBloc, CleanupState>(
      'never asks for development caches',
      setUp: () => when(() => scan(any())).thenAnswer(
        (_) async => const Success(ScanResult(items: [], unreadable: [])),
      ),
      build: build,
      act: (b) => b.add(const CleanupScanRequested()),
      verify: (_) {
        final params =
            verify(() => scan(captureAny())).captured.single as ScanParams;
        expect(params.categories, isNot(contains(CleanCategory.devCaches)));
      },
    );

    blocTest<CleanupBloc, CleanupState>(
      'the Dev scope asks only for development caches and is kept',
      setUp: () => when(() => scan(any())).thenAnswer(
        (_) async => const Success(ScanResult(items: [], unreadable: [])),
      ),
      build: () => CleanupBloc(
        scope: CleanupScope.dev,
        scanDisk: scan,
        cleanItems: clean,
        getDiskSpace: getDisk,
        openTrash: openTrash,
        getDisabled: getDisabled,
        setDisabled: setDisabled,
      ),
      act: (b) => b.add(const CleanupScanRequested()),
      expect: () => const [
        CleanupState(scope: CleanupScope.dev, status: CleanupStatus.scanning),
        CleanupState(scope: CleanupScope.dev, status: CleanupStatus.review),
      ],
      verify: (_) {
        final params =
            verify(() => scan(captureAny())).captured.single as ScanParams;
        expect(params.categories, {CleanCategory.devCaches});
      },
    );

    blocTest<CleanupBloc, CleanupState>(
      'cancelling returns to idle',
      setUp: () => when(() => scan(any())).thenAnswer((call) async {
        final params = call.positionalArguments.single as ScanParams;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Success(
          ScanResult(
            items: const [],
            unreadable: const [],
            cancelled: params.cancellation.isCancelled,
          ),
        );
      }),
      build: build,
      act: (b) => b
        ..add(const CleanupScanRequested())
        ..add(const CleanupScanCancelled()),
      wait: const Duration(milliseconds: 60),
      expect: () => [
        const CleanupState(status: CleanupStatus.scanning),
        const CleanupState(),
      ],
    );

    blocTest<CleanupBloc, CleanupState>(
      'shows a failure',
      setUp: () =>
          when(() => scan(any()))
              .thenAnswer((_) async => const ResultFailure(StorageFailure())),
      build: build,
      act: (b) => b.add(const CleanupScanRequested()),
      expect: () => [
        const CleanupState(status: CleanupStatus.scanning),
        const CleanupState(
          status: CleanupStatus.failure,
          failure: StorageFailure(),
        ),
      ],
    );
  });

  group('selection', () {
    blocTest<CleanupBloc, CleanupState>(
      'toggles one item',
      build: build,
      seed: () => review([a, big], {a, big}),
      act: (b) => b.add(CleanupItemToggled(a)),
      expect: () => [
        review([a, big], {big}),
      ],
    );

    blocTest<CleanupBloc, CleanupState>(
      'a red item cannot be selected',
      build: build,
      seed: () => review([red], {}),
      act: (b) => b
        ..add(CleanupItemToggled(red))
        ..add(const CleanupCategoryToggled(CleanCategory.appCaches)),
      expect: () => isEmpty,
    );

    blocTest<CleanupBloc, CleanupState>(
      'completes a category, then clears it',
      build: build,
      seed: () => review([a, big, log], {a, log}),
      act: (b) => b
        ..add(const CleanupCategoryToggled(CleanCategory.appCaches))
        ..add(const CleanupCategoryToggled(CleanCategory.appCaches)),
      expect: () => [
        review([a, big, log], {a, big, log}),
        review([a, big, log], {log}),
      ],
    );

    test('"all caches" leaves out logs and amber items', () {
      expect(review([a, amber, log], {}).allCaches, [a]);
    });
  });

  group('clean', () {
    final report = CleanReport(
      moved: [a],
      skipped: [SkippedItem(big, SkipReason.appOpen)],
    );

    blocTest<CleanupBloc, CleanupState>(
      'hands over exactly the confirmed items and keeps what stayed',
      setUp: () =>
          when(() => clean(any())).thenAnswer((_) async => Success(report)),
      build: build,
      seed: () => review([a, big, log], {a, big}),
      act: (b) => b.add(CleanupCleanConfirmed([a, big])),
      expect: () => [
        review(
          [a, big, log],
          {a, big},
        ).copyWith(status: CleanupStatus.cleaning),
        review(
          [big, log],
          {big},
        ).copyWith(status: CleanupStatus.done, report: report),
        review(
          [big, log],
          {big},
        ).copyWith(status: CleanupStatus.done, report: report, disk: disk),
      ],
      verify: (_) => verify(() => clean([a, big])).called(1),
    );

    blocTest<CleanupBloc, CleanupState>(
      'a second confirmation while cleaning is ignored',
      setUp: () =>
          when(() => clean(any()))
              .thenAnswer((_) => Completer<Result<CleanReport>>().future),
      build: build,
      seed: () => review([a], {a}),
      act: (b) => b
        ..add(CleanupCleanConfirmed([a]))
        ..add(CleanupCleanConfirmed([a])),
      verify: (_) => verify(() => clean(any())).called(1),
    );

    blocTest<CleanupBloc, CleanupState>(
      'an empty confirmation does nothing',
      build: build,
      seed: () => review([a], {}),
      act: (b) => b.add(const CleanupCleanConfirmed([])),
      expect: () => isEmpty,
    );
  });

  blocTest<CleanupBloc, CleanupState>(
    'opens the Trash',
    build: build,
    act: (b) => b.add(const CleanupTrashOpened()),
    verify: (_) => verify(() => openTrash(const NoParams())).called(1),
  );

  blocTest<CleanupBloc, CleanupState>(
    'closing forgets the scan and keeps the disk',
    build: build,
    seed: () => review([a], {a}).copyWith(disk: disk),
    act: (b) => b.add(const CleanupClosed()),
    expect: () => [const CleanupState(disk: disk)],
  );

  group('categories', () {
    CleanupBloc build() => CleanupBloc(
      scanDisk: scan,
      cleanItems: clean,
      getDiskSpace: getDisk,
      openTrash: openTrash,
      getDisabled: getDisabled,
      setDisabled: setDisabled,
    );

    blocTest<CleanupBloc, CleanupState>(
      'a category turned off is kept off and not scanned',
      setUp: () => when(() => scan(any())).thenAnswer(
        (_) async => const Success(ScanResult(items: [], unreadable: [])),
      ),
      build: build,
      act: (b) => b
        ..add(const CleanupCategoryEnabled(CleanCategory.logs, enabled: false))
        ..add(const CleanupScanRequested()),
      wait: const Duration(milliseconds: 10),
      verify: (b) {
        verify(() => setDisabled({CleanCategory.logs})).called(1);
        final params =
            verify(() => scan(captureAny())).captured.single as ScanParams;
        expect(params.categories, {
          CleanCategory.appCaches,
          CleanCategory.browserCaches,
        });
        expect(b.state.disabled, {CleanCategory.logs});
      },
    );

    blocTest<CleanupBloc, CleanupState>(
      'with everything off nothing is scanned',
      build: build,
      seed: () => CleanupState(disabled: CleanupScope.mac.categories),
      act: (b) => b.add(const CleanupScanRequested()),
      expect: () => isEmpty,
    );
  });
}
