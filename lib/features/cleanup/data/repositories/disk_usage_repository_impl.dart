import '../../../../core/system/disk_usage_probe.dart';
import '../../domain/entities/disk_part.dart';
import '../../domain/repositories/disk_usage_repository.dart';

final class DiskUsageRepositoryImpl implements DiskUsageRepository {
  const DiskUsageRepositoryImpl(this._probe, {required this._home});

  final DiskUsageProbe _probe;
  final String _home;

  static const _developer = 'Library/Developer';

  static const _toolFolders = [
    _developer,
    '.android',
    '.cargo',
    '.cocoapods',
    '.conda',
    '.fvm',
    '.gradle',
    '.m2',
    '.npm',
    '.nvm',
    '.pub-cache',
    '.rustup',
    '.swiftpm',
    '.yarn',
  ];

  @override
  Future<int> measure(DiskPart part) async => switch (part) {
    DiskPart.apps => await _probe.bytesOf([
      '/Applications',
      '$_home/Applications',
    ]),
    DiskPart.documents => await _inHome(['Desktop', 'Documents', 'Downloads']),
    DiskPart.media => await _inHome(['Movies', 'Music', 'Pictures']),
    // Counted once: developer data has its own part.
    DiskPart.appData => _atLeastZero(
      await _inHome(['Library']) - await _inHome([_developer]),
    ),
    DiskPart.development => await _probe.bytesOf([
      '/opt/homebrew',
      for (final folder in _toolFolders) '$_home/$folder',
    ]),
  };

  Future<int> _inHome(List<String> folders) =>
      _probe.bytesOf([for (final folder in folders) '$_home/$folder']);

  static int _atLeastZero(int bytes) => bytes < 0 ? 0 : bytes;
}
