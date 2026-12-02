import 'package:equatable/equatable.dart';

import 'clean_item.dart';

final class ScanResult extends Equatable {
  const ScanResult({
    required this.items,
    required this.unreadable,
    this.cancelled = false,
  });

  final List<CleanItem> items;

  /// Locations the app had no permission to read (RNF15).
  final List<String> unreadable;
  final bool cancelled;

  @override
  List<Object?> get props => [items, unreadable, cancelled];
}
