import 'package:flutter/services.dart';

import '../../../../core/error/app_exception.dart';

/// What only macOS can do.
abstract interface class SystemGateway {
  /// Moves [path] to the Trash. Throws [StorageException] when refused.
  Future<void> moveToTrash(String path);

  /// Whether any app in [bundleIds] is open.
  Future<bool> isAnyRunning(List<String> bundleIds);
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
}
