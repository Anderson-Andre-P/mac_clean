import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/strings/folder_strings.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../widgets/app_button.dart';
import 'folders_bloc.dart';

/// The folders of [list], with buttons to add and remove them.
class FolderListEditor extends StatelessWidget {
  const FolderListEditor(this.list, {super.key});

  final FolderList list;

  static Key addKey(FolderList list) => ValueKey('folders-add-${list.name}');
  static Key removeKey(String path) => ValueKey('folders-remove-$path');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bloc = context.read<FoldersBloc>();
    final folders = context.select<FoldersBloc, List<String>>(
      (b) => b.state.of(list),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final path in folders)
          Row(
            children: [
              Expanded(
                child: Text(
                  path,
                  style: AppTypography.body.copyWith(color: c.textPrimary),
                ),
              ),
              IconButton(
                key: removeKey(path),
                tooltip: FolderStrings.remove,
                alignment: Alignment.centerRight,
                padding: EdgeInsets.zero,
                icon: Icon(Icons.close, color: c.textSecondary),
                onPressed: () => bloc.add(FolderRemoved(list, path)),
              ),
            ],
          ),
        SizedBox(height: AppSpacing.sm),
        AppButton(
          key: addKey(list),
          label: FolderStrings.add,
          icon: Icons.create_new_folder_outlined,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.sm,
          expanded: false,
          onPressed: () => bloc.add(FolderAddRequested(list)),
        ),
      ],
    );
  }
}
