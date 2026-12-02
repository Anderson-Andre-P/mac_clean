import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/system/disk_usage_probe.dart';

void main() {
  test('adds up every line and ignores the rest', () {
    expect(DiskUsageProbe.parse('10\t/a\nnoise\n 5\t/b c\n'), 15 * 1024);
    expect(DiskUsageProbe.parse(''), 0);
  });

  test('measures real folders, never links nor missing ones', () async {
    final root = await Directory.systemTemp.createTemp('mac_clean_du');
    addTearDown(() => root.delete(recursive: true));
    await File('${root.path}/a/f').create(recursive: true);
    await File('${root.path}/a/f').writeAsBytes(List.filled(100000, 1));
    await Link('${root.path}/link').create('${root.path}/a');
    const probe = DiskUsageProbe();
    expect(await probe.bytesOf(['${root.path}/a']), greaterThan(99999));
    expect(await probe.bytesOf(['${root.path}/link', '${root.path}/gone']), 0);
  });
}
