import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/skip_reason.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/entities/inventory_kind.dart';

enum InventoryStatus { idle, searching, ready, failure }

/// Outcome of one removal; [id] makes repeated outcomes distinct.
final class InventoryNotice extends Equatable {
  const InventoryNotice(this.id, this.item, {this.skipped, this.failure});

  final int id;
  final InventoryItem item;
  final SkipReason? skipped;
  final Failure? failure;

  @override
  List<Object?> get props => [id, item, skipped, failure];
}

final class InventoryState extends Equatable {
  const InventoryState({
    required this.kind,
    this.status = InventoryStatus.idle,
    this.items = const [],
    this.removing = false,
    this.notice,
    this.failure,
  });

  final InventoryKind kind;
  final InventoryStatus status;
  final List<InventoryItem> items;
  final bool removing;
  final InventoryNotice? notice;
  final Failure? failure;

  InventoryState copyWith({
    InventoryStatus? status,
    List<InventoryItem>? items,
    bool? removing,
    InventoryNotice? notice,
    Failure? failure,
  }) => InventoryState(
    kind: kind,
    status: status ?? this.status,
    items: items ?? this.items,
    removing: removing ?? this.removing,
    notice: notice ?? this.notice,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [kind, status, items, removing, notice, failure];
}
