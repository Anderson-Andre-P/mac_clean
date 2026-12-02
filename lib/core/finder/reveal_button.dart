import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/strings/folder_strings.dart';
import '../theme/theme_context.dart';
import 'finder_bloc.dart';

/// Shows [path] in Finder, to look at it before deciding.
class RevealButton extends StatelessWidget {
  const RevealButton(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: FolderStrings.reveal,
    icon: Icon(Icons.folder_open, color: context.colors.textSecondary),
    onPressed: () => context.read<FinderBloc>().add(FinderRevealed(path)),
  );
}

/// Opens Quick Look on [path].
class PreviewButton extends StatelessWidget {
  const PreviewButton(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: FolderStrings.preview,
    icon: Icon(Icons.visibility_outlined, color: context.colors.textSecondary),
    onPressed: () => context.read<FinderBloc>().add(FinderPreviewed(path)),
  );
}
