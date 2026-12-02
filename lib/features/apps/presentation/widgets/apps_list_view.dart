import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../application/apps_bloc.dart';
import '../../domain/entities/installed_app.dart';
import '../apps_keys.dart';
import '../apps_strings.dart';

class AppsListView extends StatelessWidget {
  const AppsListView({super.key, required this.state});

  final AppsState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.all(AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppsStrings.title,
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          Text(
            AppsStrings.summary(
              state.apps.length,
              formatBytes(state.totalBytes),
            ),
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.xl),
          Expanded(
            child: state.apps.isEmpty
                ? Center(
                    child: AppEmptyView(
                      icon: Icons.apps,
                      title: AppsStrings.emptyTitle,
                      message: AppsStrings.emptyMessage,
                      actionLabel: AppsStrings.reload,
                      onAction: () =>
                          context.read<AppsBloc>().add(const AppsStarted()),
                    ),
                  )
                : ListView.builder(
                    itemCount: state.apps.length,
                    itemBuilder: (context, i) =>
                        _AppRow(app: state.apps[i], state: state),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({required this.app, required this.state});

  final InstalledApp app;
  final AppsState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bloc = context.read<AppsBloc>();
    final details = state.detailsOf(app);
    final enabled = details != null && !state.removing;
    final usage = AppsStrings.lastUsed(app.lastUsed, DateTime.now());
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          const AppIconBox(icon: Icons.apps),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(color: c.textPrimary),
                ),
                Text(
                  app.canUninstall ? usage : AppsStrings.system,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
                if (details != null)
                  Text(
                    AppsStrings.sizes(
                      formatBytes(details.appBytes),
                      formatBytes(details.otherBytes),
                    ),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Text(
            details == null
                ? AppsStrings.measuring
                : formatBytes(details.totalBytes),
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
          SizedBox(width: AppSpacing.lg),
          AppButton(
            key: AppsKeys.clearCache(app),
            label: AppsStrings.clearCache,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
            expanded: false,
            onPressed: enabled && details.caches.isNotEmpty
                ? () => bloc.add(AppsCacheCleared(app))
                : null,
          ),
          SizedBox(width: AppSpacing.sm),
          AppButton(
            key: AppsKeys.uninstall(app),
            label: AppsStrings.uninstall,
            variant: AppButtonVariant.destructiveTonal,
            size: AppButtonSize.sm,
            expanded: false,
            onPressed: enabled && app.canUninstall
                ? () => bloc.add(AppsUninstallOpened(app))
                : null,
          ),
        ],
      ),
    );
  }
}
