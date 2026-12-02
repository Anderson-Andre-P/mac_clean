import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/system/git_probe.dart';

void main() {
  late Directory root;
  late String repo;
  const probe = GitProbe();

  Future<void> git(List<String> args) async {
    final r = await Process.run('/usr/bin/git', ['-C', repo, ...args]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mac_clean_git');
    repo = '${root.path}/repo';
    await File('$repo/build/out.txt').create(recursive: true);
    await File('$repo/src/build/code.txt').create(recursive: true);
  });

  tearDown(() => root.delete(recursive: true));

  test('outside a repository nothing is tracked', () async {
    expect(await probe.isTracked('$repo/build'), isFalse);
  });

  test('tells committed folders from generated ones', () async {
    await git(['init', '-q']);
    await git(['add', 'src']);
    expect(await probe.isTracked('$repo/build'), isFalse);
    expect(await probe.isTracked('$repo/src/build'), isTrue);
  });

  test('a repository git cannot read counts as tracked', () async {
    await Directory('$repo/.git').create();
    expect(await probe.isTracked('$repo/build'), isTrue);
  });
}
