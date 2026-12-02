import 'package:equatable/equatable.dart';

import '../domain/entities/app_file.dart';
import '../domain/entities/installed_app.dart';

sealed class AppsEvent extends Equatable {
  const AppsEvent();

  @override
  List<Object?> get props => const [];
}

/// Lists the apps and measures them one by one.
final class AppsStarted extends AppsEvent {
  const AppsStarted();
}

/// Moves only the caches of [app]; the app stays.
final class AppsCacheCleared extends AppsEvent {
  const AppsCacheCleared(this.app);

  final InstalledApp app;

  @override
  List<Object?> get props => [app];
}

final class AppsUninstallOpened extends AppsEvent {
  const AppsUninstallOpened(this.app);

  final InstalledApp app;

  @override
  List<Object?> get props => [app];
}

final class AppsFileToggled extends AppsEvent {
  const AppsFileToggled(this.file);

  final AppFile file;

  @override
  List<Object?> get props => [file];
}

final class AppsUninstallClosed extends AppsEvent {
  const AppsUninstallClosed();
}

/// The user confirmed moving the selected files of the open app.
final class AppsUninstallConfirmed extends AppsEvent {
  const AppsUninstallConfirmed();
}
