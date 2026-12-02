import 'package:flutter/widgets.dart';

import '../domain/entities/app_file.dart';
import '../domain/entities/installed_app.dart';

/// Keys the widget tests use.
abstract final class AppsKeys {
  static Key clearCache(InstalledApp a) => ValueKey('apps-cache-${a.path}');
  static Key uninstall(InstalledApp a) => ValueKey('apps-remove-${a.path}');
  static Key file(AppFile f) => ValueKey('apps-file-${f.path}');
  static const move = ValueKey('apps-move');
  static const back = ValueKey('apps-back');
}
