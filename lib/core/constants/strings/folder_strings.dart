import '../../l10n/l10n.dart';

/// User-facing copy of the folder lists.
abstract final class FolderStrings {
  static String get add => L10n.current.folderAdd;
  static String get reveal => L10n.current.folderReveal;
  static String get preview => L10n.current.folderPreview;
  static String get remove => L10n.current.folderRemove;
}
