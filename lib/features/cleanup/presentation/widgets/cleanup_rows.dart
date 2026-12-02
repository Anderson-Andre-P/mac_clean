import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../application/cleanup_bloc.dart';
import '../../domain/entities/clean_category.dart';
import '../../domain/entities/clean_item.dart';
import '../../../../core/utils/risk_level.dart';
import '../bloc/expanded_categories_bloc.dart';
import '../cleanup_keys.dart';
import '../cleanup_strings.dart';
import 'cleanup_confirm.dart';

/// Header row of a category in the review.
class CleanupCategoryRow extends StatelessWidget {
  const CleanupCategoryRow({
    super.key,
    required this.category,
    required this.state,
    required this.expanded,
  });

  final CleanCategory category;
  final CleanupState state;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final items = state.itemsIn(category);
    return _Row(
      leading: AppCheckbox(
        key: CleanupKeys.check(category),
        value: state.isCategorySelected(category),
        onChanged: (_) =>
            context.read<CleanupBloc>().add(CleanupCategoryToggled(category)),
      ),
      title: CleanupStrings.category(category),
      subtitle: CleanupStrings.items(items.length),
      size: CleanupState.bytesOf(items),
      cleanKey: CleanupKeys.cleanCategory(category),
      onClean: () => confirmCleanup(context, [
        for (final item in items)
          if (item.isPreselected) item,
      ]),
      trailing: IconButton(
        key: CleanupKeys.expand(category),
        tooltip: expanded ? CleanupStrings.collapse : CleanupStrings.expand,
        icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
        onPressed: () => context.read<ExpandedCategoriesBloc>().add(
          CategoryExpansionToggled(category),
        ),
      ),
    );
  }
}

/// One removable item, under its category.
class CleanupItemRow extends StatelessWidget {
  const CleanupItemRow({super.key, required this.item, required this.selected});

  final CleanItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: AppSpacing.x3l),
    child: _Row(
      leading: AppCheckbox(
        key: CleanupKeys.checkItem(item),
        value: selected,
        onChanged: item.isSelectable
            ? (_) => context.read<CleanupBloc>().add(CleanupItemToggled(item))
            : null,
      ),
      title: item.name,
      subtitle: item.rule.reasons[CleanupStrings.language] ?? '',
      risk: item.rule.risk,
      size: item.sizeBytes,
      cleanKey: CleanupKeys.cleanItem(item),
      onClean: item.isSelectable ? () => confirmCleanup(context, [item]) : null,
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.size,
    required this.cleanKey,
    required this.onClean,
    this.risk,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final int size;
  final Key cleanKey;
  final VoidCallback? onClean;
  final RiskLevel? risk;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final risk = this.risk;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          leading,
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(color: c.textPrimary),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (risk != null) ...[
            SizedBox(width: AppSpacing.md),
            AppBadge(
              label: CleanupStrings.risk(risk),
              tone: switch (risk) {
                RiskLevel.green => AppTone.success,
                RiskLevel.amber => AppTone.alert,
                RiskLevel.red => AppTone.danger,
              },
            ),
          ],
          SizedBox(width: AppSpacing.lg),
          Text(
            formatBytes(size),
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
          SizedBox(width: AppSpacing.lg),
          AppButton(
            key: cleanKey,
            label: CleanupStrings.clean,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
            expanded: false,
            onPressed: onClean,
          ),
          if (trailing != null) ...[SizedBox(width: AppSpacing.sm), trailing!],
        ],
      ),
    );
  }
}
