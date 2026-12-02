import 'package:equatable/equatable.dart';

import '../domain/entities/inventory_item.dart';

sealed class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => const [];
}

final class InventorySearchRequested extends InventoryEvent {
  const InventorySearchRequested();
}

final class InventorySearchCancelled extends InventoryEvent {
  const InventorySearchCancelled();
}

/// The user confirmed moving one item to the Trash.
final class InventoryItemConfirmed extends InventoryEvent {
  const InventoryItemConfirmed(this.item);

  final InventoryItem item;

  @override
  List<Object?> get props => [item];
}
