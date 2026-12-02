import '../../../core/utils/risk_level.dart';
import '../../../core/utils/skip_reason.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/entities/inventory_kind.dart';
import '../../../core/l10n/l10n.dart';

/// User-facing copy of the inventory feature.
abstract final class InventoryStrings {
  static String title(InventoryKind kind) => switch (kind) {
    InventoryKind.projects => L10n.current.inventoryTitleProjects,
    InventoryKind.packages => L10n.current.inventoryTitlePackages,
    InventoryKind.emulators => L10n.current.inventoryTitleEmulators,
    InventoryKind.simulators => L10n.current.inventoryTitleSimulators,
    InventoryKind.largeFiles => L10n.current.inventoryTitleLargeFiles,
    InventoryKind.duplicates => L10n.current.inventoryTitleDuplicates,
    InventoryKind.installers => L10n.current.inventoryTitleInstallers,
    InventoryKind.oldDownloads => L10n.current.inventoryTitleOldDownloads,
  };
  static String hint(InventoryKind kind) => switch (kind) {
    InventoryKind.projects => L10n.current.inventoryHintProjects,
    InventoryKind.packages => L10n.current.inventoryHintPackages,
    InventoryKind.emulators => L10n.current.inventoryHintEmulators,
    InventoryKind.simulators => L10n.current.inventoryHintSimulators,
    InventoryKind.largeFiles => L10n.current.inventoryHintLargeFiles,
    InventoryKind.duplicates => L10n.current.inventoryHintDuplicates,
    InventoryKind.installers => L10n.current.inventoryHintInstallers,
    InventoryKind.oldDownloads => L10n.current.inventoryHintOldDownloads,
  };
  static String get oneByOne => L10n.current.inventoryOneByOne;
  static String get search => L10n.current.inventorySearch;
  static String get searchAgain => L10n.current.inventorySearchAgain;
  static String get searchingTitle => L10n.current.inventorySearchingTitle;
  static String searching(InventoryKind kind) =>
      L10n.current.inventorySearching(title(kind));
  static String get removing => L10n.current.inventoryRemoving;
  static String get deletingMessage => L10n.current.inventoryDeletingMessage;
  static String get moving => L10n.current.inventoryMoving;
  static String get movingMessage => L10n.current.inventoryMovingMessage;
  static String get cancel => L10n.current.inventoryCancel;
  static String get emptyTitle => L10n.current.inventoryEmptyTitle;
  static String get emptyMessage => L10n.current.inventoryEmptyMessage;
  static String get noFolders => L10n.current.inventoryNoFolders;
  static String get projectFolders => L10n.current.inventoryProjectFolders;
  static String get failureTitle => L10n.current.inventoryFailureTitle;
  static String get move => L10n.current.inventoryMove;

  static String summary(int n, String size) => n == 1
      ? L10n.current.inventorySummaryOne(size)
      : L10n.current.inventorySummaryOther(n, size);
  static String type(InventoryType type) => switch (type) {
    InventoryType.build => L10n.current.inventoryTypeBuild,
    InventoryType.dependencies => L10n.current.inventoryTypeDependencies,
    InventoryType.package => L10n.current.inventoryTypePackage,
    InventoryType.emulator => L10n.current.inventoryTypeEmulator,
    InventoryType.emulatorCache => L10n.current.inventoryTypeEmulatorCache,
    InventoryType.emulatorData => L10n.current.inventoryTypeEmulatorData,
    InventoryType.simulator => L10n.current.inventoryTypeSimulator,
    InventoryType.file => L10n.current.inventoryTypeFile,
    InventoryType.duplicate => L10n.current.inventoryTypeDuplicate,
    InventoryType.installer => L10n.current.inventoryTypeInstaller,
    InventoryType.download => L10n.current.inventoryTypeDownload,
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => L10n.current.inventoryRiskGreen,
    RiskLevel.amber => L10n.current.inventoryRiskAmber,
    RiskLevel.red => L10n.current.inventoryRiskRed,
  };
  static String modified(DateTime d) => modifiedOn(
    '${d.day}'.padLeft(2, '0'),
    '${d.month}'.padLeft(2, '0'),
    d.year,
  );
  static String modifiedOn(String day, String month, int year) =>
      L10n.current.inventoryModifiedOn(day, month, year);
  static String get reset => L10n.current.inventoryReset;
  static String get deleteForever => L10n.current.inventoryDeleteForever;
  static String action(InventoryItem item) => switch (item.type) {
    InventoryType.emulatorData => reset,
    InventoryType.simulator => deleteForever,
    _ => move,
  };
  static String confirmTitle(InventoryItem item) => switch (item.type) {
    InventoryType.emulatorData =>
      L10n.current.inventoryConfirmTitleEmulatorData(item.name),
    InventoryType.simulator => L10n.current.inventoryConfirmTitleSimulator(
      item.name,
    ),
    _ => L10n.current.inventoryConfirmTitle(item.name),
  };
  static String confirmMessage(InventoryItem item, String size) {
    if (item.isPermanent) {
      return L10n.current.inventoryConfirmSimulator(size);
    }
    final note = switch (item.type) {
      InventoryType.emulator => L10n.current.inventoryConfirmMessageEmulator,
      InventoryType.emulatorData =>
        L10n.current.inventoryConfirmMessageEmulatorData,
      InventoryType.dependencies =>
        L10n.current.inventoryConfirmMessageDependencies,
      InventoryType.build => L10n.current.inventoryConfirmMessageBuild,
      _ => '',
    };
    return L10n.current.inventoryConfirmMove(size, note);
  }

  static String done(InventoryItem item, String size) => switch (item.type) {
    InventoryType.emulatorData => L10n.current.inventoryDoneEmulatorData(size),
    InventoryType.simulator => L10n.current.inventoryDoneSimulator(size),
    _ => L10n.current.inventoryDone(size),
  };
  static String get notMoved => L10n.current.inventoryNotMoved;
  static String reason(SkipReason reason) => switch (reason) {
    SkipReason.blocked => L10n.current.inventoryReasonBlocked,
    SkipReason.appOpen => L10n.current.inventoryReasonAppOpen,
    SkipReason.failed => L10n.current.inventoryReasonFailed,
  };
}
