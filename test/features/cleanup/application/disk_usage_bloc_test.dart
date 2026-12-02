import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/features/cleanup/application/disk_usage_bloc.dart';
import 'package:mac_clean/features/cleanup/domain/entities/disk_part.dart';
import 'package:mac_clean/features/cleanup/domain/repositories/disk_usage_repository.dart';
import 'package:mac_clean/features/cleanup/domain/usecases/measure_disk_part.dart';
import 'package:mocktail/mocktail.dart';

class MockDiskUsageRepository extends Mock implements DiskUsageRepository {}

void main() {
  late MockDiskUsageRepository repository;

  setUpAll(() => registerFallbackValue(DiskPart.apps));
  setUp(() {
    repository = MockDiskUsageRepository();
    when(() => repository.measure(any())).thenAnswer((_) async => 2);
    when(() => repository.measure(DiskPart.media))
        .thenThrow(const StorageException('x'));
  });

  blocTest<DiskUsageBloc, DiskUsageState>(
    'measures every part once, leaving out the one that fails',
    build: () => DiskUsageBloc(MeasureDiskPart(repository)),
    act: (b) => b
      ..add(const DiskUsageRequested())
      ..add(const DiskUsageRequested()),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.measuring, isFalse);
      expect(b.state.parts.keys, isNot(contains(DiskPart.media)));
      expect(b.state.knownBytes, 8);
      verify(() => repository.measure(any())).called(DiskPart.values.length);
    },
  );
}
