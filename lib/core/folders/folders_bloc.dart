import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_exception.dart';
import '../system/system_gateway.dart';
import 'folders_store.dart';

enum FolderList { protected, projects }

sealed class FoldersEvent extends Equatable {
  const FoldersEvent(this.list);

  final FolderList list;

  @override
  List<Object?> get props => [list];
}

/// Opens the macOS folder picker.
final class FolderAddRequested extends FoldersEvent {
  const FolderAddRequested(super.list);
}

final class FolderRemoved extends FoldersEvent {
  const FolderRemoved(super.list, this.path);

  final String path;

  @override
  List<Object?> get props => [list, path];
}

final class FoldersState extends Equatable {
  const FoldersState({this.protected = const [], this.projects = const []});

  final List<String> protected;
  final List<String> projects;

  List<String> of(FolderList list) => switch (list) {
    FolderList.protected => protected,
    FolderList.projects => projects,
  };

  @override
  List<Object?> get props => [protected, projects];
}

class FoldersBloc extends Bloc<FoldersEvent, FoldersState> {
  FoldersBloc(this._store, this._system)
    : super(
        FoldersState(
          protected: [..._store.protected],
          projects: [..._store.projects],
        ),
      ) {
    on<FolderAddRequested>(_onAdd);
    on<FolderRemoved>(
      (event, emit) => _set(event.list, [
        for (final path in state.of(event.list))
          if (path != event.path) path,
      ], emit),
    );
  }

  final FoldersStore _store;
  final SystemGateway _system;

  Future<void> _onAdd(
    FolderAddRequested event,
    Emitter<FoldersState> emit,
  ) async {
    final String? path;
    try {
      path = await _system.pickFolder();
    } on AppException {
      return;
    }
    final current = state.of(event.list);
    if (path == null || current.contains(path)) return;
    await _set(event.list, [...current, path], emit);
  }

  Future<void> _set(
    FolderList list,
    List<String> paths,
    Emitter<FoldersState> emit,
  ) async {
    switch (list) {
      case FolderList.protected:
        await _store.setProtected(paths);
      case FolderList.projects:
        await _store.setProjects(paths);
    }
    emit(
      FoldersState(
        protected: [..._store.protected],
        projects: [..._store.projects],
      ),
    );
  }
}
