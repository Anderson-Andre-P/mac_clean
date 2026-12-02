/// Generated folders, by the file that must sit beside them. A folder called
/// `build` outside a project is never one of these.
abstract final class ProjectRules {
  static const _markers = <String, Set<String>>{
    'pubspec.yaml': {'build', '.dart_tool'},
    'package.json': {'node_modules'},
    'build.gradle': {'build', '.gradle'},
    'build.gradle.kts': {'build', '.gradle'},
    'settings.gradle': {'build', '.gradle'},
    'settings.gradle.kts': {'build', '.gradle'},
    'Podfile': {'Pods'},
  };

  static const dependencies = {'node_modules', 'Pods', '.dart_tool'};

  /// Generated folder names given the [files] beside them.
  static Set<String> generatedBeside(Iterable<String> files) => {
    for (final file in files) ...?_markers[file],
  };

  /// Files that make [folder] generated.
  static Iterable<String> markersOf(String folder) => [
    for (final MapEntry(:key, :value) in _markers.entries)
      if (value.contains(folder)) key,
  ];
}
