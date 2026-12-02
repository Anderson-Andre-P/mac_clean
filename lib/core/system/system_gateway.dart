import 'package:flutter/services.dart';

import '../error/app_exception.dart';

/// Capacity of the startup disk, in bytes.
typedef DiskCapacity = ({int total, int free});

/// An app bundle found on disk.
typedef NativeApp = ({
  String path,
  String bundleId,
  String name,
  DateTime? lastUsed,
});

/// What only macOS can do.
abstract interface class SystemGateway {
  /// Moves [path] to the Trash. Throws [StorageException] when refused.
  Future<void> moveToTrash(String path);

  /// Whether any app in [bundleIds] is open.
  Future<bool> isAnyRunning(List<String> bundleIds);

  Future<DiskCapacity> diskSpace();

  /// Apps in the applications folders.
  Future<List<NativeApp>> installedApps();

  /// Shows the Trash in Finder; never empties it.
  Future<void> openTrash();
}

final class MethodChannelSystemGateway implements SystemGateway {
  const MethodChannelSystemGateway();

  static const _channel = MethodChannel('mac_clean/system');

  @override
  Future<void> moveToTrash(String path) async {
    try {
      await _channel.invokeMethod<void>('moveToTrash', path);
    } on PlatformException catch (error) {
      throw StorageException('Trash refused the item', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('Trash is unavailable', cause: error);
    }
  }

  @override
  Future<bool> isAnyRunning(List<String> bundleIds) async {
    try {
      return await _channel.invokeMethod<bool>('isAnyRunning', bundleIds) ??
          true;
    } on PlatformException catch (error) {
      throw StorageException('Could not list open apps', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('Open apps are unavailable', cause: error);
    }
  }

  @override
  Future<DiskCapacity> diskSpace() async {
    try {
      final map = await _channel.invokeMapMethod<String, int>('diskSpace');
      if (map case {'total': final total, 'free': final free}) {
        return (total: total, free: free);
      }
      throw const StorageException('Invalid disk space');
    } on PlatformException catch (error) {
      throw StorageException('Could not read the disk', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('Disk space is unavailable', cause: error);
    }
  }

  @override
  Future<void> openTrash() async {
    try {
      await _channel.invokeMethod<void>('openTrash');
    } on PlatformException catch (error) {
      throw StorageException('Could not open the Trash', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('Trash is unavailable', cause: error);
    }
  }

  @override
  Future<List<NativeApp>> installedApps() async {
    try {
      final apps = await _channel.invokeListMethod<Object?>('installedApps');
      return [for (final app in apps ?? const <Object?>[]) ?parseApp(app)];
    } on PlatformException catch (error) {
      throw StorageException('Could not list the apps', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('The app list is unavailable', cause: error);
    }
  }

  /// `null` for a malformed entry: one bad bundle does not hide the others.
  static NativeApp? parseApp(Object? value) {
    if (value case {
      'path': final String path,
      'bundleId': final String bundleId,
      'name': final String name,
    }) {
      final lastUsed = value['lastUsedMs'];
      return (
        path: path,
        bundleId: bundleId,
        name: name,
        lastUsed: lastUsed is int
            ? DateTime.fromMillisecondsSinceEpoch(lastUsed)
            : null,
      );
    }
    return null;
  }
}
