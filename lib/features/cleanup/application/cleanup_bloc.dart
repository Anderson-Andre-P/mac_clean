import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/repositories/cleanup_repository.dart';
import '../domain/usecases/clean_items.dart';
import '../domain/usecases/get_disabled_categories.dart';
import '../domain/usecases/get_disk_space.dart';
import '../domain/usecases/set_disabled_categories.dart';
import '../domain/usecases/open_trash.dart';
import '../domain/usecases/scan_disk.dart';
import 'cleanup_event.dart';
import 'cleanup_state.dart';

export 'cleanup_event.dart';
export 'cleanup_state.dart';

/// Scan → review → Trash → result. Nothing leaves the disk without
/// [CleanupCleanConfirmed].
class CleanupBloc extends Bloc<CleanupEvent, CleanupState> {
  CleanupBloc({
    required this._scanDisk,
    required this._cleanItems,
    required this._getDiskSpace,
    required this._openTrash,
    required this._getDisabled,
    required this._setDisabled,
    CleanupScope scope = CleanupScope.mac,
  }) : super(CleanupState(scope: scope)) {
    on<CleanupStarted>(_onStarted);
    on<CleanupCategoryEnabled>(_onCategoryEnabled);
    on<CleanupScanRequested>(_onScan);
    on<CleanupScanCancelled>((event, emit) => _cancellation?.cancel());
    on<CleanupItemToggled>(_onItemToggled);
    on<CleanupCategoryToggled>(_onCategoryToggled);
    on<CleanupCleanConfirmed>(_onClean);
    on<CleanupTrashOpened>((event, emit) => _openTrash(const NoParams()));
    on<CleanupReviewReopened>(_onReviewReopened);
    on<CleanupClosed>(_onClosed);
  }

  final ScanDisk _scanDisk;
  final CleanItems _cleanItems;
  final GetDiskSpace _getDiskSpace;
  final OpenTrash _openTrash;
  final GetDisabledCategories _getDisabled;
  final SetDisabledCategories _setDisabled;

  ScanCancellation? _cancellation;

  bool get _isBusy =>
      state.status == CleanupStatus.scanning ||
      state.status == CleanupStatus.cleaning;

  Future<void> _onStarted(
    CleanupStarted event,
    Emitter<CleanupState> emit,
  ) async {
    final disabled = await _getDisabled(const NoParams());
    if (disabled case Success(:final value) when value.isNotEmpty) {
      emit(state.copyWith(disabled: value));
    }
    await _refreshDisk(emit);
  }

  Future<void> _onCategoryEnabled(
    CleanupCategoryEnabled event,
    Emitter<CleanupState> emit,
  ) async {
    if (_isBusy) return;
    final disabled = event.enabled
        ? state.disabled.difference({event.category})
        : {...state.disabled, event.category};
    emit(state.copyWith(disabled: disabled));
    await _setDisabled(disabled);
  }

  Future<void> _refreshDisk(Emitter<CleanupState> emit) async {
    final result = await _getDiskSpace(const NoParams());
    if (result case Success(:final value)) emit(state.copyWith(disk: value));
  }

  Future<void> _onScan(
    CleanupScanRequested event,
    Emitter<CleanupState> emit,
  ) async {
    if (_isBusy || state.activeCategories.isEmpty) return;
    final cancellation = _cancellation = ScanCancellation();
    emit(state.restarted(status: CleanupStatus.scanning));
    final result = await _scanDisk(
      ScanParams(
        categories: state.activeCategories,
        cancellation: cancellation,
        onItem: (item) => emit(state.copyWith(items: [...state.items, item])),
      ),
    );
    switch (result) {
      case Success(:final value) when value.cancelled:
        emit(state.restarted());
      case Success(:final value):
        emit(
          state.restarted(
            status: CleanupStatus.review,
            items: [...value.items]
              ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes)),
            selected: {
              for (final item in value.items)
                if (item.isPreselected) item.path,
            },
            unreadable: value.unreadable,
          ),
        );
      case ResultFailure(:final failure):
        emit(state.restarted(status: CleanupStatus.failure, failure: failure));
    }
  }

  void _onItemToggled(CleanupItemToggled event, Emitter<CleanupState> emit) {
    if (_isBusy || !event.item.isSelectable) return;
    final path = event.item.path;
    emit(
      state.copyWith(
        selected: state.selected.contains(path)
            ? state.selected.difference({path})
            : {...state.selected, path},
      ),
    );
  }

  void _onCategoryToggled(
    CleanupCategoryToggled event,
    Emitter<CleanupState> emit,
  ) {
    if (_isBusy) return;
    final paths = {
      for (final item in state.itemsIn(event.category))
        if (item.isSelectable) item.path,
    };
    emit(
      state.copyWith(
        selected: state.selected.containsAll(paths)
            ? state.selected.difference(paths)
            : state.selected.union(paths),
      ),
    );
  }

  Future<void> _onClean(
    CleanupCleanConfirmed event,
    Emitter<CleanupState> emit,
  ) async {
    if (_isBusy || event.items.isEmpty) return;
    emit(state.copyWith(status: CleanupStatus.cleaning));
    final result = await _cleanItems(event.items);
    switch (result) {
      case Success(:final value):
        final moved = {for (final item in value.moved) item.path};
        emit(
          state.copyWith(
            status: CleanupStatus.done,
            report: value,
            items: [
              for (final item in state.items)
                if (!moved.contains(item.path)) item,
            ],
            selected: state.selected.difference(moved),
          ),
        );
        await _refreshDisk(emit);
      case ResultFailure(:final failure):
        emit(state.copyWith(status: CleanupStatus.failure, failure: failure));
    }
  }

  void _onReviewReopened(
    CleanupReviewReopened event,
    Emitter<CleanupState> emit,
  ) {
    if (_isBusy) return;
    emit(state.copyWith(status: CleanupStatus.review));
  }

  void _onClosed(CleanupClosed event, Emitter<CleanupState> emit) {
    if (_isBusy) return;
    emit(state.restarted());
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
