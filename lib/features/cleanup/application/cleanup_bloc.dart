import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/clean_category.dart';
import '../domain/repositories/cleanup_repository.dart';
import '../domain/usecases/clean_items.dart';
import '../domain/usecases/get_disk_space.dart';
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
  }) : super(const CleanupState()) {
    on<CleanupStarted>((event, emit) => _refreshDisk(emit));
    on<CleanupScanRequested>(_onScan);
    on<CleanupScanCancelled>((event, emit) => _cancellation?.cancel());
    on<CleanupItemToggled>(_onItemToggled);
    on<CleanupCategoryToggled>(_onCategoryToggled);
    on<CleanupCleanConfirmed>(_onClean);
    on<CleanupTrashOpened>((event, emit) => _openTrash(const NoParams()));
    on<CleanupReviewReopened>(_onReviewReopened);
    on<CleanupClosed>(_onClosed);
  }

  /// "All Mac caches": development caches have their own screen.
  static const categories = {
    CleanCategory.appCaches,
    CleanCategory.browserCaches,
    CleanCategory.logs,
  };

  final ScanDisk _scanDisk;
  final CleanItems _cleanItems;
  final GetDiskSpace _getDiskSpace;
  final OpenTrash _openTrash;

  ScanCancellation? _cancellation;

  bool get _isBusy =>
      state.status == CleanupStatus.scanning ||
      state.status == CleanupStatus.cleaning;

  Future<void> _refreshDisk(Emitter<CleanupState> emit) async {
    final result = await _getDiskSpace(const NoParams());
    if (result case Success(:final value)) emit(state.copyWith(disk: value));
  }

  Future<void> _onScan(
    CleanupScanRequested event,
    Emitter<CleanupState> emit,
  ) async {
    if (_isBusy) return;
    final cancellation = _cancellation = ScanCancellation();
    emit(CleanupState(status: CleanupStatus.scanning, disk: state.disk));
    final result = await _scanDisk(
      ScanParams(
        categories: categories,
        cancellation: cancellation,
        onItem: (item) => emit(state.copyWith(items: [...state.items, item])),
      ),
    );
    switch (result) {
      case Success(:final value) when value.cancelled:
        emit(CleanupState(disk: state.disk));
      case Success(:final value):
        emit(
          CleanupState(
            status: CleanupStatus.review,
            disk: state.disk,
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
        emit(
          CleanupState(
            status: CleanupStatus.failure,
            disk: state.disk,
            failure: failure,
          ),
        );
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
    emit(CleanupState(disk: state.disk));
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
