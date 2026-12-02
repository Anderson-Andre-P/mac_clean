import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/failure_strings.dart';
import '../../../../core/finder/reveal_button.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_adaptive_row.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/dialogs/app_progress_dialog.dart';
import '../../application/space_map_bloc.dart';
import '../../domain/entities/space_entry.dart';
import '../space_map_keys.dart';
import '../space_map_strings.dart';

class SpaceMapPage extends StatelessWidget {
  const SpaceMapPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<SpaceMapBloc, SpaceMapState>(
      builder: (context, state) => AppProgressDialog(
        progress: state.status == SpaceMapStatus.measuring
            ? AppProgress(
                title: SpaceMapStrings.measuringTitle,
                message: SpaceMapStrings.measuringMessage,
                detail: state.entries.isEmpty
                    ? null
                    : SpaceMapStrings.progress(
                        state.measuredCount,
                        state.entries.length,
                      ),
                value: state.entries.isEmpty
                    ? null
                    : state.measuredCount / state.entries.length,
                cancelLabel: SpaceMapStrings.stop,
                cancelKey: SpaceMapKeys.stop,
                onCancel: () =>
                    context.read<SpaceMapBloc>().add(const SpaceMapCancelled()),
              )
            : null,
        child: AppPage(
          header: [
            Text(
              SpaceMapStrings.title,
              style: AppTypography.display.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            ..._header(context, state),
            SizedBox(height: AppSpacing.lg),
          ],
          itemCount: state.visibleEntries.length,
          itemBuilder: (context, i) => _EntryRow(
            entry: state.visibleEntries[i],
            largest: state.entries.first.sizeBytes ?? 0,
          ),
        ),
      ),
    ),
  );

  List<Widget> _header(BuildContext context, SpaceMapState state) {
    final bloc = context.read<SpaceMapBloc>();
    final body = AppTypography.body.copyWith(
      color: context.colors.textSecondary,
    );
    return [
      Text(SpaceMapStrings.hint, style: body),
      SizedBox(height: AppSpacing.xl),
      if (state.status == SpaceMapStatus.idle)
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            key: SpaceMapKeys.start,
            label: SpaceMapStrings.start,
            size: AppButtonSize.md,
            expanded: false,
            onPressed: () => bloc.add(const SpaceMapOpened()),
          ),
        )
      else
        AppAdaptiveRow(
          body: Text(
            [
              state.trail.length < 2
                  ? SpaceMapStrings.home
                  : state.trail
                        .skip(1)
                        .map((p) => p.split('/').last)
                        .join(' › '),
              formatBytes(state.totalBytes),
            ].join(' · '),
            style: body,
          ),
          trailing: [
            if (state.trail.length > 1)
              AppButton(
                key: SpaceMapKeys.back,
                label: SpaceMapStrings.back,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
                expanded: false,
                onPressed: () => bloc.add(const SpaceMapClosed()),
              ),
          ],
        ),
      if (state.status == SpaceMapStatus.ready && state.entries.isNotEmpty) ...[
        SizedBox(height: AppSpacing.md),
        AppSearchField(
          key: ValueKey(state.trail.last),
          hint: SpaceMapStrings.search,
          initialText: state.query,
          onChanged: (text) => bloc.add(SpaceMapQueryChanged(text)),
        ),
        if (state.visibleEntries.isEmpty) ...[
          SizedBox(height: AppSpacing.md),
          Text(SpaceMapStrings.noMatch, style: body),
        ],
      ],
      if (state.status == SpaceMapStatus.failure)
        Text(
          '${SpaceMapStrings.failureTitle}. ${FailureStrings.of(state.failure)}',
          style: body,
        ),
      if (state.status == SpaceMapStatus.ready && state.entries.isEmpty)
        AppEmptyView(
          icon: Icons.folder_open,
          title: SpaceMapStrings.emptyTitle,
          message: SpaceMapStrings.emptyMessage,
        ),
    ];
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.largest});

  final SpaceEntry entry;
  final int largest;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = entry.sizeBytes;
    return AppAdaptiveRow(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      leading: Icon(
        entry.isFolder
            ? Icons.folder_outlined
            : Icons.insert_drive_file_outlined,
        size: AppSizes.icon,
        color: c.textSecondary,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.name,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: size == null || largest == 0 ? 0 : size / largest,
          ),
        ],
      ),
      trailing: [
        AppRowColumn(
          width: AppSizes.columnBadge,
          child: entry.partial
              ? AppBadge(label: SpaceMapStrings.partial)
              : null,
        ),
        AppRowColumn(
          width: AppSizes.columnSize,
          child: Text(
            size == null ? SpaceMapStrings.notMeasured : formatBytes(size),
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
        ),
        RevealButton(entry.path),
        AppRowColumn(
          width: AppSizes.columnAction,
          child: !entry.isFolder
              ? null
              : AppButton(
                  key: SpaceMapKeys.open(entry.path),
                  label: SpaceMapStrings.open,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  expanded: false,
                  onPressed: () => context.read<SpaceMapBloc>().add(
                    SpaceMapOpened(entry.path),
                  ),
                ),
        ),
      ],
    );
  }
}
