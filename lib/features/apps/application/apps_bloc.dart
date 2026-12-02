import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/app_file.dart';
import '../domain/entities/app_report.dart';
import '../domain/entities/installed_app.dart';
import '../domain/usecases/inspect_app.dart';
import '../domain/usecases/list_apps.dart';
import '../domain/usecases/remove_app_files.dart';
import 'apps_event.dart';
import 'apps_state.dart';

export 'apps_event.dart';
export 'apps_state.dart';

/// Installed apps: clear only the cache, or uninstall with chosen leftovers.
class AppsBloc extends Bloc<AppsEvent, AppsState> {
  AppsBloc({
    required this._listApps,
    required this._inspectApp,
    required this._removeFiles,
  }) : super(const AppsState()) {
    on<AppsStarted>(_onStarted);
    on<AppsQueryChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
    on<AppsCacheCleared>(_onCacheCleared);
    on<AppsUninstallOpened>(_onOpened);
    on<AppsFileToggled>(_onFileToggled);
    on<AppsUninstallClosed>(_onClosed);
    on<AppsUninstallConfirmed>(_onConfirmed);
  }

  final ListApps _listApps;
  final InspectApp _inspectApp;
  final RemoveAppFiles _removeFiles;

  /// Only the newest listing keeps measuring.
  int _listing = 0;

  Future<void> _onStarted(AppsStarted event, Emitter<AppsState> emit) async {
    if (state.removing) return;
    final listing = ++_listing;
    emit(AppsState(notice: state.notice, query: state.query));
    final result = await _listApps(const NoParams());
    if (listing != _listing) return;
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(status: AppsStatus.ready, apps: value));
        for (final app in value) {
          final details = await _inspectApp(app);
          if (isClosed || listing != _listing) return;
          // Removed, or already measured again, while waiting.
          if (!state.apps.contains(app) || state.detailsOf(app) != null) {
            continue;
          }
          if (details case Success(:final value)) {
            emit(state.copyWith(details: {...state.details, app.path: value}));
          }
        }
      case ResultFailure(:final failure):
        emit(state.copyWith(status: AppsStatus.failure, failure: failure));
    }
  }

  Future<void> _onCacheCleared(
    AppsCacheCleared event,
    Emitter<AppsState> emit,
  ) async {
    final caches = state.detailsOf(event.app)?.caches ?? const <AppFile>[];
    if (state.removing || caches.isEmpty) return;
    await _remove(event.app, caches, emit);
  }

  void _onOpened(AppsUninstallOpened event, Emitter<AppsState> emit) {
    final details = state.detailsOf(event.app);
    if (state.removing || details == null || !event.app.canUninstall) return;
    emit(
      state.copyWith(
        opened: () => event.app,
        selected: {
          for (final f in details.files)
            if (f.isPreselected) f.path,
        },
      ),
    );
  }

  void _onFileToggled(AppsFileToggled event, Emitter<AppsState> emit) {
    if (state.removing || !event.file.isSelectable) return;
    final path = event.file.path;
    emit(
      state.copyWith(
        selected: state.selected.contains(path)
            ? state.selected.difference({path})
            : {...state.selected, path},
      ),
    );
  }

  void _onClosed(AppsUninstallClosed event, Emitter<AppsState> emit) {
    if (state.removing) return;
    emit(state.copyWith(opened: () => null, selected: const {}));
  }

  Future<void> _onConfirmed(
    AppsUninstallConfirmed event,
    Emitter<AppsState> emit,
  ) async {
    final app = state.opened;
    final files = state.selectedFiles;
    if (app == null || state.removing || files.isEmpty) return;
    await _remove(app, files, emit);
  }

  Future<void> _remove(
    InstalledApp app,
    List<AppFile> files,
    Emitter<AppsState> emit,
  ) async {
    emit(state.copyWith(removing: true));
    final noticeId = (state.notice?.id ?? 0) + 1;
    switch (await _removeFiles(RemoveAppFilesParams(app, files))) {
      case ResultFailure(:final failure):
        emit(
          state.copyWith(
            removing: false,
            notice: AppsNotice(noticeId, failure: failure),
          ),
        );
      case Success(value: final AppReport report) when report.removedApp:
        emit(
          state.copyWith(
            removing: false,
            apps: [
              for (final a in state.apps)
                if (a != app) a,
            ],
            details: {...state.details}..remove(app.path),
            opened: () => null,
            selected: const {},
            notice: AppsNotice(noticeId, report: report),
          ),
        );
      case Success(value: final AppReport report):
        final details = await _inspectApp(app);
        emit(
          state.copyWith(
            removing: false,
            details: {
              ...state.details,
              if (details case Success(:final value)) app.path: value,
            },
            selected: {
              for (final path in state.selected)
                if (!report.moved.any((f) => f.path == path)) path,
            },
            notice: AppsNotice(noticeId, report: report),
          ),
        );
    }
  }
}
