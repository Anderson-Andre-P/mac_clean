import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/folders/folder_list.dart';
import '../../../../core/folders/folders_bloc.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/inventory_bloc.dart';
import '../../domain/entities/inventory_kind.dart';
import '../inventory_keys.dart';
import '../inventory_strings.dart';
import '../widgets/inventory_row.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<InventoryBloc, InventoryState>(
      listenWhen: (before, after) =>
          after.notice != null && before.notice != after.notice,
      listener: (context, state) => _show(context, state.notice!),
      builder: (context, state) => AppPage(
        header: [
          Text(
            InventoryStrings.title(state.kind),
            style: AppTypography.display.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          Text(
            InventoryStrings.hint(state.kind),
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          Text(
            InventoryStrings.oneByOne,
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          if (state.kind == InventoryKind.projects) ...[
            const SectionOverline(InventoryStrings.projectFolders),
            SizedBox(height: AppSpacing.sm),
            const FolderListEditor(FolderList.projects),
            SizedBox(height: AppSpacing.xl),
          ],
          ..._status(context, state),
          SizedBox(height: AppSpacing.lg),
        ],
        itemCount: state.items.length,
        itemBuilder: (context, i) =>
            InventoryRow(item: state.items[i], enabled: !state.removing),
      ),
    ),
  );

  List<Widget> _status(BuildContext context, InventoryState state) {
    final bloc = context.read<InventoryBloc>();
    final body = AppTypography.body.copyWith(
      color: context.colors.textSecondary,
    );
    if (state.status == InventoryStatus.searching) {
      return [
        Text(InventoryStrings.searching, style: body),
        SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            key: InventoryKeys.cancel,
            label: InventoryStrings.cancel,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.md,
            expanded: false,
            onPressed: () => bloc.add(const InventorySearchCancelled()),
          ),
        ),
      ];
    }
    final needsFolder =
        state.kind == InventoryKind.projects &&
        context.select<FoldersBloc, bool>((b) => b.state.projects.isEmpty);
    return [
      if (state.status == InventoryStatus.failure)
        Text(
          '${InventoryStrings.failureTitle}. ${state.failure?.message ?? ''}',
          style: body,
        ),
      if (state.status == InventoryStatus.ready)
        state.items.isEmpty
            ? const AppEmptyView(
                icon: Icons.check_circle_outline,
                title: InventoryStrings.emptyTitle,
                message: InventoryStrings.emptyMessage,
              )
            : Text(
                InventoryStrings.summary(
                  state.items.length,
                  formatBytes(
                    state.items.fold(0, (sum, i) => sum + i.sizeBytes),
                  ),
                ),
                style: body,
              ),
      if (needsFolder) Text(InventoryStrings.noFolders, style: body),
      SizedBox(height: AppSpacing.md),
      Align(
        alignment: Alignment.centerLeft,
        child: AppButton(
          key: InventoryKeys.search,
          label: state.status == InventoryStatus.idle
              ? InventoryStrings.search
              : InventoryStrings.searchAgain,
          icon: Icons.search,
          size: AppButtonSize.md,
          expanded: false,
          onPressed: state.removing || needsFolder
              ? null
              : () => bloc.add(const InventorySearchRequested()),
        ),
      ),
    ];
  }

  static void _show(BuildContext context, InventoryNotice notice) {
    final skipped = notice.skipped;
    if (notice.failure case final failure?) {
      AppSnackbar.error(context, failure.message);
    } else if (skipped != null) {
      AppSnackbar.warning(
        context,
        InventoryStrings.notMoved,
        description: InventoryStrings.reason(skipped),
      );
    } else {
      AppSnackbar.success(
        context,
        InventoryStrings.moved(formatBytes(notice.item.sizeBytes)),
      );
    }
  }
}
