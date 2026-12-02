import 'package:flutter/widgets.dart';

/// Keys the widget tests use.
abstract final class SpaceMapKeys {
  static const start = ValueKey('space-start');
  static const stop = ValueKey('space-stop');
  static const back = ValueKey('space-back');
  static Key open(String path) => ValueKey('space-open-$path');
}
