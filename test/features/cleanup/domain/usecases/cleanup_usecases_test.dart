import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/error/failure.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_category.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_item.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_report.dart';
import 'package:mac_clean/features/cleanup/domain/entities/clean_rule.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/features/cleanup/domain/entities/scan_result.dart';
import 'package:mac_clean/features/cleanup/domain/repositories/cleanup_repository.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/clean_items.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/scan_disk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCleanupRepository extends Mock implements CleanupRepository {}

CleanItem _item(RiskLevel risk) => CleanItem(
  path: '/Users/ana/Library/Caches/${risk.name}',
  sizeBytes: 1,
  rule: CleanRule(
    id: 'r',
    category: CleanCategory.appCaches,
    risk: risk,
    reasons: const {},
    paths: const [],
  ),
);

void main() {
  late MockCleanupRepository repository;
  final green = _item(RiskLevel.green);
  final red = _item(RiskLevel.red);

  setUpAll(() => registerFallbackValue(ScanCancellation()));
  setUp(() => repository = MockCleanupRepository());

  test('only green items are preselected', () {
    expect(green.isPreselected, isTrue);
    expect(_item(RiskLevel.amber).isPreselected, isFalse);
    expect(red.isPreselected, isFalse);
    expect(red.isSelectable, isFalse);
  });

  test('CleanItems never hands a red item to the repository', () async {
    when(
      () => repository.moveToTrash([green]),
    ).thenAnswer((_) async => CleanReport(moved: [green], skipped: const []));
    final result = await CleanItems(repository)([green, red]);
    expect(
      result,
      Success(
        CleanReport(
          moved: [green],
          skipped: [SkippedItem(red, SkipReason.blocked)],
        ),
      ),
    );
    verify(() => repository.moveToTrash([green])).called(1);
  });

  test('CleanItems returns a failure instead of throwing', () async {
    when(() => repository.moveToTrash(any()))
        .thenThrow(const StorageException('x'));
    expect(
      await CleanItems(repository)([green]),
      const ResultFailure<CleanReport>(StorageFailure()),
    );
  });

  test('ScanDisk returns the result or a failure', () async {
    final params = ScanParams(
      categories: const {CleanCategory.logs},
      cancellation: ScanCancellation(),
    );
    const found = ScanResult(items: [], unreadable: []);
    when(
      () => repository.scan(
        categories: any(named: 'categories'),
        cancellation: any(named: 'cancellation'),
        onItem: any(named: 'onItem'),
      ),
    ).thenAnswer((_) async => found);
    expect(await ScanDisk(repository)(params), const Success(found));

    when(
      () => repository.scan(
        categories: any(named: 'categories'),
        cancellation: any(named: 'cancellation'),
        onItem: any(named: 'onItem'),
      ),
    ).thenThrow(const StorageException('x'));
    expect(
      await ScanDisk(repository)(params),
      const ResultFailure<ScanResult>(StorageFailure()),
    );
  });
}
