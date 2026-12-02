import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/utils/risk_level.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_inline_alert.dart';
import '../../../../core/widgets/dialogs/app_dialog.dart';
import '../../application/apps_bloc.dart';
import '../../domain/entities/app_file.dart';
import '../../domain/entities/installed_app.dart';
import '../apps_keys.dart';
import '../apps_strings.dart';

/// Every file that would be moved, before anything is (RF19).
class AppUninstallView extends StatelessWidget {
  const AppUninstallView({super.key, required this.app, required this.state});

  final InstalledApp app;
  final AppsState state;

  Future<void> _confirm(BuildContext context, String size) async {
    final bloc = context.read<AppsBloc>();
    final confirmed = await AppDialog.confirm(
      context,
      title: AppsStrings.confirmTitle(app.name),
      message: AppsStrings.confirmMessage(state.selectedFiles.length, size),
      confirmLabel: AppsStrings.move,
      icon: Icons.delete_outline,
      destructive: true,
    );
    if (confirmed) bloc.add(const AppsUninstallConfirmed());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final files = state.detailsOf(app)?.files ?? const <AppFile>[];
    final selected = state.selectedFiles;
    final size = formatBytes(selected.fold(0, (s, f) => s + f.sizeBytes));
    return Padding(
      padding: EdgeInsets.all(AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppButton(
            key: AppsKeys.back,
            label: AppsStrings.back,
            icon: Icons.arrow_back,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
            expanded: false,
            onPressed: state.removing
                ? null
                : () =>
                      context.read<AppsBloc>().add(const AppsUninstallClosed()),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            AppsStrings.uninstallTitle(app.name),
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          Text(
            app.bundleId,
            style: AppTypography.mono.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.lg),
          const AppInlineAlert(
            message: AppsStrings.hint,
            tone: AppTone.info,
            icon: Icons.info_outline,
          ),
          SizedBox(height: AppSpacing.lg),
          Expanded(
            child: ListView.builder(
              itemCount: files.length,
              itemBuilder: (context, i) => _FileRow(
                file: files[i],
                selected: state.selected.contains(files[i].path),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppsStrings.selection(selected.length, size),
                  style: AppTypography.section.copyWith(color: c.textPrimary),
                ),
              ),
              AppButton(
                key: AppsKeys.move,
                label: AppsStrings.move,
                variant: AppButtonVariant.destructive,
                size: AppButtonSize.md,
                expanded: false,
                loading: state.removing,
                onPressed: selected.isEmpty
                    ? null
                    : () => _confirm(context, size),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.selected});

  final AppFile file;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          AppCheckbox(
            key: AppsKeys.file(file),
            value: selected,
            onChanged: file.isSelectable
                ? (_) => context.read<AppsBloc>().add(AppsFileToggled(file))
                : null,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppsStrings.kind(file.kind),
                  style: AppTypography.label.copyWith(color: c.textPrimary),
                ),
                Text(
                  file.path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          AppBadge(
            label: AppsStrings.risk(file.risk),
            tone: switch (file.risk) {
              RiskLevel.green => AppTone.success,
              RiskLevel.amber => AppTone.alert,
              RiskLevel.red => AppTone.danger,
            },
          ),
          SizedBox(width: AppSpacing.lg),
          Text(
            formatBytes(file.sizeBytes),
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
