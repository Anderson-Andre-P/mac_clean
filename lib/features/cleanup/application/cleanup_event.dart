import 'package:equatable/equatable.dart';

import '../domain/entities/clean_category.dart';
import '../domain/entities/clean_item.dart';

sealed class CleanupEvent extends Equatable {
  const CleanupEvent();

  @override
  List<Object?> get props => const [];
}

/// Includes or leaves out a category in the next scans.
final class CleanupCategoryEnabled extends CleanupEvent {
  const CleanupCategoryEnabled(this.category, {required this.enabled});

  final CleanCategory category;
  final bool enabled;

  @override
  List<Object?> get props => [category, enabled];
}

/// The screen opened: read the disk capacity.
final class CleanupStarted extends CleanupEvent {
  const CleanupStarted();
}

final class CleanupScanRequested extends CleanupEvent {
  const CleanupScanRequested();
}

final class CleanupScanCancelled extends CleanupEvent {
  const CleanupScanCancelled();
}

final class CleanupItemToggled extends CleanupEvent {
  const CleanupItemToggled(this.item);

  final CleanItem item;

  @override
  List<Object?> get props => [item];
}

/// Selects the whole category, or clears it when already fully selected.
final class CleanupCategoryToggled extends CleanupEvent {
  const CleanupCategoryToggled(this.category);

  final CleanCategory category;

  @override
  List<Object?> get props => [category];
}

/// The user confirmed moving exactly [items] to the Trash.
final class CleanupCleanConfirmed extends CleanupEvent {
  const CleanupCleanConfirmed(this.items);

  final List<CleanItem> items;

  @override
  List<Object?> get props => [items];
}

final class CleanupTrashOpened extends CleanupEvent {
  const CleanupTrashOpened();
}

/// From the result back to what is still left to review.
final class CleanupReviewReopened extends CleanupEvent {
  const CleanupReviewReopened();
}

final class CleanupClosed extends CleanupEvent {
  const CleanupClosed();
}
