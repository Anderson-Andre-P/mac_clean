import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';
import '../domain/entities/clean_category.dart';
import '../domain/entities/clean_item.dart';
import '../domain/entities/clean_report.dart';
import '../domain/entities/disk_space.dart';

/// What a cleanup screen covers.
enum CleanupScope {
  /// Apps, browsers and logs.
  mac({
    CleanCategory.appCaches,
    CleanCategory.browserCaches,
    CleanCategory.logs,
  }),

  /// Development tools, only in Dev Mode.
  dev({CleanCategory.devCaches});

  const CleanupScope(this.categories);

  final Set<CleanCategory> categories;
}

enum CleanupStatus { idle, scanning, review, cleaning, done, failure }

final class CleanupState extends Equatable {
  const CleanupState({
    this.scope = CleanupScope.mac,
    this.status = CleanupStatus.idle,
    this.disk,
    this.disabled = const {},
    this.items = const [],
    this.selected = const {},
    this.unreadable = const [],
    this.report,
    this.failure,
  });

  final CleanupScope scope;
  final CleanupStatus status;
  final DiskSpace? disk;

  /// Categories the user turned off.
  final Set<CleanCategory> disabled;
  final List<CleanItem> items;

  /// Paths of the selected items.
  final Set<String> selected;
  final List<String> unreadable;
  final CleanReport? report;
  final Failure? failure;

  Set<CleanCategory> get activeCategories =>
      scope.categories.difference(disabled);

  List<CleanItem> get selectedItems => [
    for (final item in items)
      if (selected.contains(item.path)) item,
  ];

  /// Every cache the rules call safe, logs excluded.
  List<CleanItem> get allCaches => [
    for (final item in items)
      if (item.isPreselected && item.rule.category != CleanCategory.logs) item,
  ];

  List<CleanItem> itemsIn(CleanCategory category) => [
    for (final item in items)
      if (item.rule.category == category) item,
  ];

  bool isCategorySelected(CleanCategory category) =>
      itemsIn(category).every((i) => selected.contains(i.path));

  static int bytesOf(List<CleanItem> items) =>
      items.fold(0, (sum, item) => sum + item.sizeBytes);

  /// A new step of the flow: keeps only what outlives it.
  CleanupState restarted({
    CleanupStatus status = CleanupStatus.idle,
    List<CleanItem> items = const [],
    Set<String> selected = const {},
    List<String> unreadable = const [],
    Failure? failure,
  }) => CleanupState(
    scope: scope,
    disk: disk,
    disabled: disabled,
    status: status,
    items: items,
    selected: selected,
    unreadable: unreadable,
    failure: failure,
  );

  CleanupState copyWith({
    CleanupStatus? status,
    DiskSpace? disk,
    Set<CleanCategory>? disabled,
    List<CleanItem>? items,
    Set<String>? selected,
    List<String>? unreadable,
    CleanReport? report,
    Failure? failure,
  }) => CleanupState(
    scope: scope,
    status: status ?? this.status,
    disk: disk ?? this.disk,
    disabled: disabled ?? this.disabled,
    items: items ?? this.items,
    selected: selected ?? this.selected,
    unreadable: unreadable ?? this.unreadable,
    report: report ?? this.report,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    scope,
    status,
    disk,
    disabled,
    items,
    selected,
    unreadable,
    report,
    failure,
  ];
}
