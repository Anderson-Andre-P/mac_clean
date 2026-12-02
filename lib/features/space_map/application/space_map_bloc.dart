import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/utils/search.dart';
import '../domain/entities/space_entry.dart';
import '../domain/usecases/list_space.dart';
import '../domain/usecases/measure_space.dart';

sealed class SpaceMapEvent extends Equatable {
  const SpaceMapEvent();

  @override
  List<Object?> get props => const [];
}

/// Shows [folder]; `null` is the user's own folder.
final class SpaceMapOpened extends SpaceMapEvent {
  const SpaceMapOpened([this.folder]);

  final String? folder;

  @override
  List<Object?> get props => [folder];
}

/// Back to the folder that holds the current one.
final class SpaceMapClosed extends SpaceMapEvent {
  const SpaceMapClosed();
}

/// Stops measuring and shows what is known so far.
final class SpaceMapCancelled extends SpaceMapEvent {
  const SpaceMapCancelled();
}

/// Shows only entries whose name matches, extension included.
final class SpaceMapQueryChanged extends SpaceMapEvent {
  const SpaceMapQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

enum SpaceMapStatus { idle, measuring, ready, failure }

final class SpaceMapState extends Equatable {
  const SpaceMapState({
    this.status = SpaceMapStatus.idle,
    this.trail = const [],
    this.entries = const [],
    this.failure,
    this.query = '',
  });

  final SpaceMapStatus status;

  /// Open folders, from the user's own to the current one.
  final List<String> trail;

  /// Measured ones first, largest first.
  final List<SpaceEntry> entries;
  final Failure? failure;
  final String query;

  List<SpaceEntry> get visibleEntries {
    final wanted = normalizeForSearch(query);
    return [
      for (final entry in entries)
        if (normalizeForSearch(entry.name).contains(wanted)) entry,
    ];
  }

  int get measuredCount => entries.where((e) => e.sizeBytes != null).length;

  int get totalBytes => entries.fold(0, (sum, e) => sum + (e.sizeBytes ?? 0));

  @override
  List<Object?> get props => [status, trail, entries, failure, query];
}

/// Where the space goes. Read-only: it never removes anything.
class SpaceMapBloc extends Bloc<SpaceMapEvent, SpaceMapState> {
  SpaceMapBloc({required this._list, required this._measure})
    : super(const SpaceMapState()) {
    on<SpaceMapOpened>((event, emit) => _open(event.folder, emit));
    on<SpaceMapCancelled>(_onCancelled);
    // Each folder starts without a query.
    on<SpaceMapQueryChanged>(
      (event, emit) => emit(
        SpaceMapState(
          status: state.status,
          trail: state.trail,
          entries: state.entries,
          failure: state.failure,
          query: event.query,
        ),
      ),
    );
    on<SpaceMapClosed>((event, emit) async {
      if (state.trail.length < 2) return;
      await _open(state.trail[state.trail.length - 2], emit);
    });
  }

  final ListSpace _list;
  final MeasureSpace _measure;

  /// Only the newest folder keeps measuring.
  int _opening = 0;

  void _onCancelled(SpaceMapCancelled event, Emitter<SpaceMapState> emit) {
    if (state.status != SpaceMapStatus.measuring) return;
    _opening++;
    emit(
      state.entries.isEmpty
          ? const SpaceMapState()
          : SpaceMapState(
              status: SpaceMapStatus.ready,
              trail: state.trail,
              entries: state.entries,
            ),
    );
  }

  Future<void> _open(String? folder, Emitter<SpaceMapState> emit) async {
    final opening = ++_opening;
    bool isStale() => isClosed || opening != _opening;
    final known = folder == null ? -1 : state.trail.indexOf(folder);
    final before = switch (folder) {
      null => const <String>[],
      _ when known >= 0 => state.trail.sublist(0, known),
      _ => state.trail,
    };
    emit(
      SpaceMapState(
        status: SpaceMapStatus.measuring,
        trail: [...before, ?folder],
      ),
    );
    final listed = await _list(folder);
    if (isStale()) return;
    switch (listed) {
      case ResultFailure(:final failure):
        emit(
          SpaceMapState(
            status: SpaceMapStatus.failure,
            trail: state.trail,
            failure: failure,
          ),
        );
      case Success(value: (final path, final entries)):
        final trail = [...before, path];
        final measured = <SpaceEntry>[];
        final pending = [...entries];
        SpaceMapState current(SpaceMapStatus status) => SpaceMapState(
          status: status,
          trail: trail,
          entries: [...measured, ...pending],
        );
        emit(current(SpaceMapStatus.measuring));
        while (pending.isNotEmpty) {
          final entry = pending.first;
          final result = await _measure(MeasureSpaceParams(entry, isStale));
          if (isStale()) return;
          pending.removeAt(0);
          measured
            ..add(switch (result) {
              Success(:final value) => value,
              ResultFailure() => SpaceEntry(
                path: entry.path,
                isFolder: entry.isFolder,
                sizeBytes: 0,
                partial: true,
              ),
            })
            ..sort((a, b) => b.sizeBytes!.compareTo(a.sizeBytes!));
          // Loose files are instant: only folders are worth a frame.
          if (entry.isFolder) emit(current(SpaceMapStatus.measuring));
        }
        emit(current(SpaceMapStatus.ready));
    }
  }
}
