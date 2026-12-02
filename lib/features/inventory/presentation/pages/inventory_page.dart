import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/failure_strings.dart';
import '../../../../core/folders/folder_list.dart';
import '../../../../core/folders/folders_bloc.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_adaptive_row.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/dialogs/app_progress_dialog.dart';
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
      builder: (context, state) => AppProgressDialog(
        progress: _progress(context, state),
        child: AppPage(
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
              SectionOverline(InventoryStrings.projectFolders),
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
    ),
  );

  static AppProgress? _progress(BuildContext context, InventoryState state) {
    if (state.status == InventoryStatus.searching) {
      return AppProgress(
        title: InventoryStrings.searchingTitle,
        message: InventoryStrings.searching(state.kind),
        cancelLabel: InventoryStrings.cancel,
        cancelKey: InventoryKeys.cancel,
        onCancel: () =>
            context.read<InventoryBloc>().add(const InventorySearchCancelled()),
      );
    }
    if (!state.removing) return null;
    return state.kind == InventoryKind.simulators
        ? AppProgress(
            title: InventoryStrings.removing,
            message: InventoryStrings.deletingMessage,
          )
        : AppProgress(
            title: InventoryStrings.moving,
            message: InventoryStrings.movingMessage,
          );
  }

  List<Widget> _status(BuildContext context, InventoryState state) {
    final bloc = context.read<InventoryBloc>();
    final body = AppTypography.body.copyWith(
      color: context.colors.textSecondary,
    );
    final needsFolder =
        state.kind == InventoryKind.projects &&
        context.select<FoldersBloc, bool>((b) => b.state.projects.isEmpty);
    final onSearch = state.removing || needsFolder
        ? null
        : () => bloc.add(const InventorySearchRequested());
    if (state.status == InventoryStatus.ready && state.items.isEmpty) {
      return [
        AppEmptyView(
          key: InventoryKeys.empty,
          icon: Icons.check_circle_outline,
          title: InventoryStrings.emptyTitle,
          message: needsFolder
              ? InventoryStrings.noFolders
              : InventoryStrings.emptyMessage,
          actionLabel: onSearch == null ? null : InventoryStrings.searchAgain,
          onAction: onSearch,
        ),
      ];
    }
    final search = AppButton(
      key: InventoryKeys.search,
      label: state.status == InventoryStatus.idle
          ? InventoryStrings.search
          : InventoryStrings.searchAgain,
      icon: Icons.search,
      size: AppButtonSize.md,
      expanded: false,
      onPressed: onSearch,
    );
    final text = switch (state.status) {
      _ when needsFolder => InventoryStrings.noFolders,
      InventoryStatus.failure =>
        '${InventoryStrings.failureTitle}. ${FailureStrings.of(state.failure)}',
      InventoryStatus.ready => InventoryStrings.summary(
        state.items.length,
        formatBytes(state.items.fold(0, (sum, i) => sum + i.sizeBytes)),
      ),
      _ => null,
    };
    return [
      if (text == null)
        Align(alignment: Alignment.centerLeft, child: search)
      else
        AppAdaptiveRow(
          body: Text(text, style: body),
          trailing: [search],
        ),
    ];
  }

  static void _show(BuildContext context, InventoryNotice notice) {
    final skipped = notice.skipped;
    if (notice.failure case final failure?) {
      AppSnackbar.error(context, FailureStrings.of(failure));
    } else if (skipped != null) {
      AppSnackbar.warning(
        context,
        InventoryStrings.notMoved,
        description: InventoryStrings.reason(skipped),
      );
    } else {
      AppSnackbar.success(
        context,
        InventoryStrings.done(notice.item, formatBytes(notice.item.sizeBytes)),
      );
    }
  }
}
