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
  file,
  duplicate,
  installer,
  download,
}

/// One thing the user may move to the Trash, always on its own.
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

  String get name => isEmulator ? group : path.split('/').last;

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
