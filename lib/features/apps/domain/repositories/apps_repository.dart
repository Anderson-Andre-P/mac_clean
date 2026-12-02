import '../entities/app_details.dart';
import '../entities/app_file.dart';
import '../entities/app_report.dart';
import '../entities/installed_app.dart';

abstract interface class AppsRepository {
  Future<List<InstalledApp>> list();

  /// Measures the app and finds what it left around. Never changes the disk.
  Future<AppDetails> inspect(InstalledApp app);

  /// Moves [files] of [app] to the Trash. When the app itself is among them
  /// and cannot be moved, nothing else is.
  Future<AppReport> moveToTrash(InstalledApp app, List<AppFile> files);
}
