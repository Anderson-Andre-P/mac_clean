import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/access/disk_access_bloc.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:mocktail/mocktail.dart';

class MockSystemGateway extends Mock implements SystemGateway {}

void main() {
  late MockSystemGateway system;
  setUp(() => system = MockSystemGateway());

  for (final granted in [true, false]) {
    blocTest<DiskAccessBloc, DiskAccessState>(
      'reports $granted',
      setUp: () =>
          when(system.hasFullDiskAccess).thenAnswer((_) async => granted),
      build: () => DiskAccessBloc(system),
      act: (b) => b.add(const DiskAccessChecked()),
      expect: () => [DiskAccessState(granted: granted)],
    );
  }

  blocTest<DiskAccessBloc, DiskAccessState>(
    'a failed check counts as missing',
    setUp: () =>
        when(system.hasFullDiskAccess).thenThrow(const StorageException('x')),
    build: () => DiskAccessBloc(system),
    act: (b) => b.add(const DiskAccessChecked()),
    expect: () => const [DiskAccessState()],
  );

  blocTest<DiskAccessBloc, DiskAccessState>(
    'failing to open the settings is harmless',
    setUp: () =>
        when(system.openPrivacySettings).thenThrow(const StorageException('x')),
    build: () => DiskAccessBloc(system),
    act: (b) => b.add(const DiskAccessSettingsOpened()),
    expect: () => isEmpty,
    verify: (_) => verify(system.openPrivacySettings).called(1),
  );
}
