import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/entities/inventory_kind.dart';
import '../domain/repositories/inventory_repository.dart';
import '../domain/usecases/remove_inventory_item.dart';
import '../domain/usecases/search_inventory.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

export 'inventory_event.dart';
export 'inventory_state.dart';

/// One list of things removed only one at a time.
class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  InventoryBloc({
    required this._search,
    required this._remove,
    required InventoryKind kind,
  }) : super(InventoryState(kind: kind)) {
    on<InventorySearchRequested>(_onSearch);
    on<InventorySearchCancelled>(_onCancelled);
    on<InventoryItemConfirmed>(_onConfirmed);
  }

  final SearchInventory _search;
  final RemoveInventoryItem _remove;
  SearchCancellation? _cancellation;

  Future<void> _onSearch(
    InventorySearchRequested event,
    Emitter<InventoryState> emit,
  ) async {
    if (state.removing || state.status == InventoryStatus.searching) return;
    final cancellation = _cancellation = SearchCancellation();
    emit(
      InventoryState(
        kind: state.kind,
        status: InventoryStatus.searching,
        notice: state.notice,
      ),
    );
    final result = await _search(
      SearchInventoryParams(state.kind, cancellation),
    );
    if (cancellation.isCancelled) return;
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        status: InventoryStatus.ready,
        items: value,
      ),
      ResultFailure(:final failure) => state.copyWith(
        status: InventoryStatus.failure,
        failure: failure,
      ),
    });
  }

  void _onCancelled(
    InventorySearchCancelled event,
    Emitter<InventoryState> emit,
  ) {
    if (state.status != InventoryStatus.searching) return;
    _cancellation?.cancel();
    emit(InventoryState(kind: state.kind, notice: state.notice));
  }

  Future<void> _onConfirmed(
    InventoryItemConfirmed event,
    Emitter<InventoryState> emit,
  ) async {
    final item = event.item;
    if (state.removing || !state.items.contains(item)) return;
    emit(state.copyWith(removing: true));
    final id = (state.notice?.id ?? 0) + 1;
    final result = await _remove(item);
    emit(switch (result) {
      Success(value: null) => state.copyWith(
        removing: false,
        items: _without(item),
        notice: InventoryNotice(id, item),
      ),
      Success(:final value) => state.copyWith(
        removing: false,
        notice: InventoryNotice(id, item, skipped: value),
      ),
      ResultFailure(:final failure) => state.copyWith(
        removing: false,
        notice: InventoryNotice(id, item, failure: failure),
      ),
    });
    // The rows of one emulator share files: measure them again.
    if (item.isEmulator && !isClosed) add(const InventorySearchRequested());
  }

  /// Drops [removed], what was inside it, and duplicates left without a copy.
  List<InventoryItem> _without(InventoryItem removed) {
    final left = <InventoryItem>[];
    for (final item in state.items) {
      if (item == removed || item.path.startsWith('${removed.path}/')) continue;
      if (!item.twins.contains(removed.path)) {
        left.add(item);
        continue;
      }
      final twins = [
        for (final twin in item.twins)
          if (twin != removed.path) twin,
      ];
      if (twins.isNotEmpty) left.add(item.withTwins(twins));
    }
    return left;
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
