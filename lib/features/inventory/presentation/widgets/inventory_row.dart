import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/finder/reveal_button.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/utils/risk_level.dart';
import '../../../../core/widgets/app_adaptive_row.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/dialogs/app_dialog.dart';
import '../../application/inventory_bloc.dart';
import '../../domain/entities/inventory_item.dart';
import '../inventory_keys.dart';
import '../inventory_strings.dart';

class InventoryRow extends StatelessWidget {
  const InventoryRow({super.key, required this.item, required this.enabled});

  final InventoryItem item;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final caption = AppTypography.caption.copyWith(color: c.textSecondary);
    final modified = item.modified;
    return AppAdaptiveRow(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
          // The whole path: names like "build" say nothing by themselves.
          Text(item.path, style: caption),
          Text(
            [
              InventoryStrings.type(item.type),
              if (modified != null) InventoryStrings.modified(modified),
            ].join(' · '),
            style: caption,
          ),
        ],
      ),
      trailing: [
        AppRowColumn(
          width: AppSizes.columnBadge,
          child: AppBadge(
            label: InventoryStrings.risk(item.risk),
            tone: switch (item.risk) {
              RiskLevel.green => AppTone.success,
              RiskLevel.amber => AppTone.alert,
              RiskLevel.red => AppTone.danger,
            },
          ),
        ),
        AppRowColumn(
          width: AppSizes.columnSize,
          child: Text(
            formatBytes(item.sizeBytes),
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
        ),
        if (!item.isPermanent) PreviewButton(item.path),
        RevealButton(item.path),
        AppButton(
          key: InventoryKeys.remove(item),
          label: InventoryStrings.action(item),
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.sm,
          expanded: false,
          onPressed: enabled && item.isRemovable ? () => _ask(context) : null,
        ),
      ],
    );
  }

  Future<void> _ask(BuildContext context) async {
    final bloc = context.read<InventoryBloc>();
    final confirmed = await AppDialog.confirm(
      context,
      title: InventoryStrings.confirmTitle(item),
      message: InventoryStrings.confirmMessage(
        item,
        formatBytes(item.sizeBytes),
      ),
      confirmLabel: InventoryStrings.action(item),
      destructive: item.isPermanent,
      icon: item.isPermanent
          ? Icons.warning_amber_rounded
          : Icons.delete_outline,
    );
    if (confirmed) bloc.add(InventoryItemConfirmed(item));
  }
}
