import 'package:equatable/equatable.dart';

import 'clean_item.dart';

/// Why an item stayed on disk.
enum SkipReason {
  /// Refused by the safety rules.
  blocked,

  /// The app that owns it is open.
  appOpen,

  /// The system could not move it.
  failed,
}

final class SkippedItem extends Equatable {
  const SkippedItem(this.item, this.reason);

  final CleanItem item;
  final SkipReason reason;

  @override
  List<Object?> get props => [item, reason];
}

/// Outcome of a batch. Moved items are in the Trash, so the space is only
/// freed once the user empties it.
final class CleanReport extends Equatable {
  const CleanReport({required this.moved, required this.skipped});

  final List<CleanItem> moved;
  final List<SkippedItem> skipped;

  int get movedBytes => moved.fold(0, (sum, item) => sum + item.sizeBytes);

  @override
  List<Object?> get props => [moved, skipped];
}
