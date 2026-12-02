import '../../../../core/system/disk_scanner.dart';
import '../../../../core/system/safe_trash.dart';
import '../../../../core/system/system_gateway.dart';
import '../../../../core/utils/path_guard.dart';
import '../../../../core/utils/risk_level.dart';
import '../../domain/entities/app_details.dart';
import '../../domain/entities/app_file.dart';
import '../../domain/entities/app_report.dart';
import '../../domain/entities/installed_app.dart';
import '../../domain/repositories/apps_repository.dart';

typedef _Place = ({String path, AppFileKind kind, RiskLevel risk});

final class AppsRepositoryImpl implements AppsRepository {
  const AppsRepositoryImpl({
    required this._guard,
    required this._scanner,
    required this._system,
    required this._trash,
  });

  final PathGuard _guard;
  final DiskScanner _scanner;
  final SystemGateway _system;
  final SafeTrash _trash;

  @override
  Future<List<InstalledApp>> list() async => [
    for (final app in await _system.installedApps())
      InstalledApp(
        path: app.path,
        bundleId: app.bundleId,
        name: app.name,
        lastUsed: app.lastUsed,
        canUninstall:
            _guard.appRootOf(app.path) != null &&
            PathGuard.isRemovableBundle(app.bundleId),
      ),
  ];

  @override
  Future<AppDetails> inspect(InstalledApp app) async {
    final files = <AppFile>[
      AppFile(
        path: app.path,
        kind: AppFileKind.app,
        // Amber: the user decides. Red: comes with macOS.
        risk: app.canUninstall ? RiskLevel.amber : RiskLevel.red,
        sizeBytes: (await _scanner.inspect(app.path)).sizeBytes,
      ),
    ];
    for (final place in _placesOf(app)) {
      if (!await _scanner.isUnlinked(place.path, _guard.home)) continue;
      final info = await _scanner.inspect(place.path);
      if (info.sizeBytes == 0 && !info.unreadable) continue;
      final isBlocked =
          info.hasProtected || info.unreadable || !_guard.canRemove(place.path);
      files.add(
        AppFile(
          path: place.path,
          kind: place.kind,
          risk: isBlocked ? RiskLevel.red : place.risk,
          sizeBytes: info.sizeBytes,
        ),
      );
    }
    return AppDetails(files);
  }

  /// Where macOS apps keep files, always by exact bundle id. Matching by name
  /// would reach folders shared by other apps of the same vendor.
  List<_Place> _placesOf(InstalledApp app) {
    final id = app.bundleId;
    if (!PathGuard.isBundleId(id)) return const [];
    final library = '${_guard.home}/Library';
    return [
      (
        path: '$library/Caches/$id',
        kind: AppFileKind.cache,
        risk: RiskLevel.green,
      ),
      (
        path: '$library/Containers/$id/Data/Library/Caches',
        kind: AppFileKind.cache,
        risk: RiskLevel.green,
      ),
      (
        path: '$library/Logs/$id',
        kind: AppFileKind.logs,
        risk: RiskLevel.green,
      ),
      // Only with the app: alone, they would just reset its windows.
      if (app.canUninstall) ...[
        (
          path: '$library/Saved Application State/$id.savedState',
          kind: AppFileKind.savedState,
          risk: RiskLevel.green,
        ),
        (
          path: '$library/Preferences/$id.plist',
          kind: AppFileKind.preferences,
          risk: RiskLevel.amber,
        ),
        for (final folder in const [
          'Application Support',
          'HTTPStorages',
          'WebKit',
        ])
          (
            path: '$library/$folder/$id',
            kind: AppFileKind.data,
            risk: RiskLevel.amber,
          ),
      ],
    ];
  }

  @override
  Future<AppReport> moveToTrash(InstalledApp app, List<AppFile> files) async {
    final places = {for (final place in _placesOf(app)) place.path};
    final moved = <AppFile>[];
    final skipped = <(AppFile, SkipReason)>[];
    SkipReason? appFailure;

    // The app first: if it stays, its data must stay too.
    final ordered = [
      ...files.where((f) => f.kind == AppFileKind.app),
      ...files.where((f) => f.kind != AppFileKind.app),
    ];
    for (final file in ordered) {
      final SkipReason? reason;
      if (appFailure != null) {
        reason = appFailure;
      } else if (file.risk == RiskLevel.red) {
        reason = SkipReason.blocked;
      } else if (file.kind == AppFileKind.app) {
        reason = file.path == app.path
            ? await _trash.moveApp(app.path, bundleId: app.bundleId)
            : SkipReason.blocked;
        appFailure = reason;
      } else if (places.contains(file.path)) {
        reason = await _trash.move(file.path, owners: [app.bundleId]);
      } else {
        reason = SkipReason.blocked;
      }
      reason == null ? moved.add(file) : skipped.add((file, reason));
    }
    return AppReport(moved: moved, skipped: skipped);
  }
}
