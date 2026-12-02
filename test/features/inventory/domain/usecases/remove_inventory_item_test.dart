import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/error/result.dart';
import 'package:mac_clean/core/utils/risk_level.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/entities/inventory_kind.dart';
import 'package:mac_clean/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:mac_clean/features/inventory/domain/usecases/remove_inventory_item.dart';
import 'package:mac_clean/features/inventory/domain/usecases/search_inventory.dart';
import 'package:mocktail/mocktail.dart';

class MockInventoryRepository extends Mock implements InventoryRepository {}

InventoryItem _item(RiskLevel risk, {int size = 1}) => InventoryItem(
  paths: ['/h/a$size'],
  type: InventoryType.file,
  group: 'g',
  sizeBytes: size,
  risk: risk,
);

void main() {
  late MockInventoryRepository repository;

  setUpAll(() {
    registerFallbackValue(_item(RiskLevel.green));
    registerFallbackValue(InventoryKind.projects);
    registerFallbackValue(SearchCancellation());
  });
  setUp(() => repository = MockInventoryRepository());

  test('red never reaches the repository', () async {
    final result = await RemoveInventoryItem(repository)(_item(RiskLevel.red));
    expect((result as Success<SkipReason?>).value, SkipReason.blocked);
    verifyNever(() => repository.moveToTrash(any()));
  });

  test('failures do not throw', () async {
    when(() => repository.moveToTrash(any()))
        .thenThrow(const StorageException('x'));
    expect(
      await RemoveInventoryItem(repository)(_item(RiskLevel.amber)),
      isA<ResultFailure<SkipReason?>>(),
    );
  });

  test('search puts the largest first', () async {
    when(() => repository.search(any(), any())).thenAnswer(
      (_) async => [_item(RiskLevel.amber), _item(RiskLevel.amber, size: 9)],
    );
    final result = await SearchInventory(repository)(
      SearchInventoryParams(InventoryKind.largeFiles, SearchCancellation()),
    );
    expect((result as Success<List<InventoryItem>>).value.first.sizeBytes, 9);
  });
}
