import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/system/disk_usage_probe.dart';
import 'package:mac_clean/features/cleanup/data/repositories/disk_usage_repository_impl.dart';
import 'package:mac_clean/features/cleanup/domain/entities/disk_part.dart';

class _FakeProbe extends DiskUsageProbe {
  const _FakeProbe(this.sizes);

  final Map<String, int> sizes;

  @override
  Future<int> bytesOf(Iterable<String> paths) async =>
      paths.fold<int>(0, (sum, p) => sum + (sizes[p] ?? 0));
}

void main() {
  test('developer data is counted only once', () async {
    const repository = DiskUsageRepositoryImpl(
      _FakeProbe({
        '/h/Library': 100,
        '/h/Library/Developer': 30,
        '/h/.gradle': 5,
        '/h/Downloads': 7,
        '/h/Movies': 8,
        '/Applications': 9,
      }),
      home: '/h',
    );
    expect(
      {
        for (final part in DiskPart.values)
          part: await repository.measure(part),
      },
      {
        DiskPart.apps: 9,
        DiskPart.documents: 7,
        DiskPart.media: 8,
        DiskPart.appData: 70,
        DiskPart.development: 35,
      },
    );
  });
}
