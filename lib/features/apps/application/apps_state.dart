import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/search.dart';
import '../domain/entities/app_details.dart';
import '../domain/entities/app_file.dart';
import '../domain/entities/app_report.dart';
import '../domain/entities/installed_app.dart';

enum AppsStatus { loading, ready, failure }

/// Outcome of a removal, shown once. [id] makes equal outcomes distinct.
final class AppsNotice extends Equatable {
  const AppsNotice(this.id, {this.report, this.failure});

  final int id;
  final AppReport? report;
  final Failure? failure;

  @override
  List<Object?> get props => [id, report, failure];
}

final class AppsState extends Equatable {
  const AppsState({
    this.status = AppsStatus.loading,
    this.apps = const [],
    this.details = const {},
    this.opened,
    this.selected = const {},
    this.removing = false,
    this.notice,
    this.failure,
    this.query = '',
  });

  final AppsStatus status;
  final List<InstalledApp> apps;

  /// By app path; missing while still being measured.
  final Map<String, AppDetails> details;

  /// App being uninstalled.
  final InstalledApp? opened;

  /// Paths of the selected files of [opened].
  final Set<String> selected;
  final bool removing;
  final AppsNotice? notice;
  final Failure? failure;
  final String query;

  List<InstalledApp> get visibleApps {
    final wanted = normalizeForSearch(query);
    return [
      for (final app in apps)
        if (normalizeForSearch(app.name).contains(wanted)) app,
    ];
  }

  AppDetails? detailsOf(InstalledApp app) => details[app.path];

  List<AppFile> get selectedFiles => [
    if (opened case final app?)
      for (final f in detailsOf(app)?.files ?? const <AppFile>[])
        if (selected.contains(f.path)) f,
  ];

  int get totalBytes =>
      details.values.fold(0, (sum, details) => sum + details.totalBytes);

  AppsState copyWith({
    AppsStatus? status,
    List<InstalledApp>? apps,
    Map<String, AppDetails>? details,
    InstalledApp? Function()? opened,
    Set<String>? selected,
    bool? removing,
    AppsNotice? notice,
    Failure? failure,
    String? query,
  }) => AppsState(
    status: status ?? this.status,
    apps: apps ?? this.apps,
    details: details ?? this.details,
    opened: opened == null ? this.opened : opened(),
    selected: selected ?? this.selected,
    removing: removing ?? this.removing,
    notice: notice ?? this.notice,
    failure: failure ?? this.failure,
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [
    status,
    apps,
    details,
    opened,
    selected,
    removing,
    notice,
    failure,
    query,
  ];
}
