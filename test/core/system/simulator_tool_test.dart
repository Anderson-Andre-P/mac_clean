import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/error/app_exception.dart';
import 'package:mac_clean/core/system/simulator_tool.dart';
import 'package:mac_clean/core/utils/path_guard.dart';
import 'package:mac_clean/core/utils/skip_reason.dart';

void main() {
  const id = '1919C860-E282-4F8F-9ABB-DC2695A075B6';
  const home = '/Users/ana';
  const devices = '$home/Library/Developer/CoreSimulator/Devices';
  late List<List<String>> calls;
  late Map<String, Object?> device;
  late int toolsExit;
  late int findExit;
  late int deleteExit;
  late String? output;

  setUp(() {
    calls = [];
    toolsExit = 0;
    findExit = 0;
    deleteExit = 0;
    output = null;
    device = {
      'udid': id,
      'name': 'iPhone 17',
      'state': 'Shutdown',
      'dataPath': '$devices/$id/data',
    };
  });

  // A fake: no test ever reaches the real simctl.
  Future<ProcessResult> run(String command, List<String> args) async {
    calls.add([command, ...args]);
    if (command == '/usr/bin/xcode-select') {
      return ProcessResult(0, toolsExit, '', '');
    }
    if (args.first == '--find') return ProcessResult(0, findExit, '', '');
    if (args[1] == 'delete') return ProcessResult(0, deleteExit, '', '');
    final list = {
      'devices': {
        'com.apple.CoreSimulator.SimRuntime.iOS-26-5': [device, 'noise', 3],
      },
    };
    return ProcessResult(0, 0, output ?? jsonEncode(list), '');
  }

  SimulatorTool tool({List<String> protected = const []}) =>
      SimulatorTool(PathGuard(home: home, protectedPaths: protected), run);
  bool deleted() => calls.any((c) => c.contains('delete'));

  test('lists what it understands', () async {
    final found = (await tool().list()).single;
    expect(found.name, 'iPhone 17');
    expect(found.runtime, 'iOS 26.5');
    expect(found.path, '$devices/$id');
    expect(found.isShutdown, isTrue);
  });

  test('without Xcode there is nothing, and no installer opens', () async {
    toolsExit = 2;
    expect(await tool().list(), isEmpty);
    expect(calls, hasLength(1));
    toolsExit = 0;
    findExit = 72;
    expect(await tool().list(), isEmpty);
  });

  test('an unreadable answer is an error', () async {
    for (final text in ['no', '[]', '{"devices":[]}']) {
      output = text;
      await expectLater(
        tool().list(),
        throwsA(isA<StorageException>()),
        reason: text,
      );
    }
  });

  test('deletes exactly one, by id', () async {
    expect(await tool().delete(id), isNull);
    expect(calls.last, ['/usr/bin/xcrun', 'simctl', 'delete', id]);
  });

  test('never deletes by a word or an unknown id', () async {
    for (final bad in ['all', 'unavailable', '', '$id all', 'iPhone 17']) {
      expect(await tool().delete(bad), SkipReason.blocked, reason: bad);
    }
    expect(calls, isEmpty);
    expect(await tool().delete(id.replaceFirst('1', '2')), SkipReason.blocked);
    expect(deleted(), isFalse);
  });

  test('an open simulator stays', () async {
    for (final state in ['Booted', 'Booting', 'Shutting Down', 'Creating']) {
      device['state'] = state;
      expect(await tool().delete(id), SkipReason.appOpen, reason: state);
    }
    expect(deleted(), isFalse);
  });

  test('one kept outside the usual folder stays', () async {
    device['dataPath'] = '/Volumes/x/$id/data';
    expect(await tool().delete(id), SkipReason.blocked);
    expect(deleted(), isFalse);
  });

  test('a protected simulator stays', () async {
    final result = await tool(protected: [devices]).delete(id);
    expect(result, SkipReason.blocked);
    expect(deleted(), isFalse);
  });

  test('a refusal by the tool is reported', () async {
    deleteExit = 1;
    expect(await tool().delete(id), SkipReason.failed);
  });
}
