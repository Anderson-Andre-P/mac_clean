import 'dart:convert';
import 'dart:io';

import '../error/app_exception.dart';
import '../utils/path_guard.dart';
import '../utils/skip_reason.dart';

/// One iOS, watchOS, tvOS or visionOS simulator of this Mac.
final class Simulator {
  const Simulator({
    required this.id,
    required this.name,
    required this.runtime,
    required this.path,
    required this.isShutdown,
  });

  final String id;
  final String name;

  /// Such as `iOS 26.5`.
  final String runtime;

  /// Its own folder.
  final String path;
  final bool isShutdown;

  static final _id = RegExp(r'^[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}$');

  static bool isId(String text) => _id.hasMatch(text);
}

typedef CommandRunner = Future<ProcessResult> Function(
  String command,
  List<String> arguments,
);

/// Lists and deletes simulators with Apple's own tool.
///
/// The only removal of the app that skips the Trash: Xcode keeps a registry of
/// simulators, and moving their folder would leave it broken. One at a time,
/// always by id, never `all`.
class SimulatorTool {
  const SimulatorTool(this._guard, [this._run = Process.run]);

  final PathGuard _guard;
  final CommandRunner _run;

  String get _devices =>
      '${_guard.home}/Library/Developer/CoreSimulator/Devices';

  /// Empty when Xcode is not installed.
  Future<List<Simulator>> list() async {
    try {
      // Without the developer tools /usr/bin/xcrun opens an installer.
      final tools = await _run('/usr/bin/xcode-select', ['-p']);
      if (tools.exitCode != 0) return const [];
      final found = await _run('/usr/bin/xcrun', ['--find', 'simctl']);
      if (found.exitCode != 0) return const [];
      final result = await _run('/usr/bin/xcrun', [
        'simctl',
        'list',
        'devices',
        '-j',
      ]);
      if (result.exitCode != 0) {
        throw const StorageException('Could not list the simulators');
      }
      return _parse('${result.stdout}');
    } on ProcessException catch (error) {
      throw StorageException('Could not list the simulators', cause: error);
    }
  }

  /// Deletes one simulator for good; `null` means it is gone. Everything is
  /// read again: it must still exist, be shut down and live in [_devices].
  Future<SkipReason?> delete(String id) async {
    if (!Simulator.isId(id)) return SkipReason.blocked;
    final simulator = (await list()).where((s) => s.id == id).firstOrNull;
    if (simulator == null || !_guard.canRemove(simulator.path)) {
      return SkipReason.blocked;
    }
    if (!simulator.isShutdown) return SkipReason.appOpen;
    try {
      final result = await _run('/usr/bin/xcrun', ['simctl', 'delete', id]);
      return result.exitCode == 0 ? null : SkipReason.failed;
    } on ProcessException catch (error) {
      throw StorageException('Could not delete the simulator', cause: error);
    }
  }

  List<Simulator> _parse(String output) {
    final Object? json;
    try {
      json = jsonDecode(output);
    } on FormatException catch (error) {
      throw StorageException('Unreadable simulators', cause: error);
    }
    if (json is! Map || json['devices'] is! Map) {
      throw const StorageException('Unreadable simulators');
    }
    return [
      for (final MapEntry(:key, :value) in (json['devices'] as Map).entries)
        if (value is List)
          for (final device in value) ?_device('$key', device),
    ];
  }

  /// `null` for what it does not fully understand.
  Simulator? _device(String runtime, Object? json) => switch (json) {
    {
      'udid': final String id,
      'name': final String name,
      'state': final String state,
      'dataPath': final String data,
    }
        when Simulator.isId(id) && data == '$_devices/$id/data' =>
      Simulator(
        id: id,
        name: name,
        runtime: _runtimeName(runtime),
        path: '$_devices/$id',
        isShutdown: state == 'Shutdown',
      ),
    _ => null,
  };

  /// `com.apple.CoreSimulator.SimRuntime.iOS-26-5` reads `iOS 26.5`.
  static String _runtimeName(String id) {
    final parts = id.split('.').last.split('-');
    return '${parts.first} ${parts.skip(1).join('.')}'.trim();
  }
}
