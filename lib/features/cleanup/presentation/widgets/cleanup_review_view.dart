import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_inline_alert.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../application/cleanup_bloc.dart';
import '../../domain/entities/clean_category.dart';
import '../bloc/expanded_categories_bloc.dart';
import '../cleanup_keys.dart';
import '../cleanup_strings.dart';
import 'cleanup_rows.dart';
import 'cleanup_confirm.dart';
import 'cleanup_title.dart';

class CleanupReviewView extends StatelessWidget {
  const CleanupReviewView({super.key, required this.state});

  final CleanupState state;

  @override
  Widget build(BuildContext context) {
    final expanded = context.select(
      (ExpandedCategoriesBloc b) => b.state.expanded,
    );
    // Flattened, so hundreds of items stay lazy.
    final rows = <Widget Function()>[
      for (final category in CleanCategory.values)
        if (state.itemsIn(category) case final items when items.isNotEmpty) ...[
          () => CleanupCategoryRow(
            category: category,
            state: state,
            expanded: expanded.contains(category),
          ),
          if (expanded.contains(category))
            for (final item in items)
              () => CleanupItemRow(
                item: item,
                selected: state.selected.contains(item.path),
              ),
        ],
    ];
    return Padding(
      padding: EdgeInsets.all(AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CleanupTitle(CleanupStrings.reviewTitle),
          if (state.unreadable.isNotEmpty) ...[
            AppInlineAlert(
              message: CleanupStrings.unreadable(state.unreadable.length),
              tone: AppTone.alert,
              icon: Icons.lock_outline,
            ),
            SizedBox(height: AppSpacing.md),
          ],
          if (rows.isEmpty)
            Expanded(
              child: Center(
                child: AppEmptyView(
                  icon: Icons.check_circle_outline,
                  title: CleanupStrings.emptyTitle,
                  message: CleanupStrings.emptyMessage,
                  actionLabel: CleanupStrings.scanAgain,
                  onAction: () => context.read<CleanupBloc>().add(
                    const CleanupScanRequested(),
                  ),
                ),
              ),
            )
          else ...[
            const AppInlineAlert(
              message: CleanupStrings.reviewHint,
              tone: AppTone.info,
              icon: Icons.info_outline,
            ),
            SizedBox(height: AppSpacing.lg),
            Expanded(
              child: ListView.builder(
                itemCount: rows.length,
                itemBuilder: (context, i) => rows[i](),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            _Footer(state: state),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});

  final CleanupState state;

  @override
  Widget build(BuildContext context) {
    final selected = state.selectedItems;
    final caches = state.allCaches;
    return Row(
      children: [
        Expanded(
          child: Text(
            CleanupStrings.selection(
              selected.length,
              formatBytes(CleanupState.bytesOf(selected)),
            ),
            style: AppTypography.section.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        AppButton(
          key: CleanupKeys.cleanAll,
          label: CleanupStrings.cleanAllCaches,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.md,
          expanded: false,
          onPressed: caches.isEmpty
              ? null
              : () => confirmCleanup(context, caches, allCaches: true),
        ),
        SizedBox(width: AppSpacing.md),
        AppButton(
          key: CleanupKeys.cleanSelected,
          label: CleanupStrings.cleanSelected,
          size: AppButtonSize.md,
          expanded: false,
          onPressed: selected.isEmpty
              ? null
              : () => confirmCleanup(context, selected),
        ),
      ],
    );
  }
}
