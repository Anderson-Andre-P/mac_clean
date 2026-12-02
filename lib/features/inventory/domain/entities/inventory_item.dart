import 'package:equatable/equatable.dart';

import '../../../../core/utils/risk_level.dart';

enum InventoryType {
  build,
  dependencies,
  package,
  emulator,
  emulatorCache,

  /// Data of an emulator: without it, it starts as new.
  emulatorData,

  /// Deleted for good by Apple's tool, the only type that skips the Trash.
  simulator,
  file,
  duplicate,
  installer,
  download,
}

/// One thing the user may remove, always on its own.
final class InventoryItem extends Equatable {
  const InventoryItem({
    required this.paths,
    required this.type,
    required this.group,
    required this.sizeBytes,
    required this.risk,
    this.modified,
    this.twins = const [],
  });

  /// Usually one; an Android emulator is a folder and its `.ini`.
  final List<String> paths;
  final InventoryType type;

  /// Project, emulator or set of duplicates it is listed under.
  final String group;
  final int sizeBytes;
  final RiskLevel risk;
  final DateTime? modified;

  /// Paths of the identical copies of a duplicate.
  final List<String> twins;

  String get path => paths.first;

  String get name => isEmulator || isPermanent ? group : path.split('/').last;

  /// Cannot be restored from the Trash.
  bool get isPermanent => type == InventoryType.simulator;

  bool get isEmulator => switch (type) {
    InventoryType.emulator ||
    InventoryType.emulatorCache ||
    InventoryType.emulatorData => true,
    _ => false,
  };

  bool get isRemovable => risk != RiskLevel.red;

  InventoryItem withTwins(List<String> twins) => InventoryItem(
    paths: paths,
    type: type,
    group: group,
    sizeBytes: sizeBytes,
    risk: risk,
    modified: modified,
    twins: twins,
  );

  @override
  List<Object?> get props => [
    paths,
    type,
    group,
    sizeBytes,
    risk,
    modified,
    twins,
  ];
}
