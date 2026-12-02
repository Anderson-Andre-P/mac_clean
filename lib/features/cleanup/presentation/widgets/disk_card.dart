import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_chart_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_segmented_bar.dart';
import '../../application/disk_usage_bloc.dart';
import '../../domain/entities/disk_part.dart';
import '../../domain/entities/disk_space.dart';
import '../cleanup_strings.dart';

/// The startup disk, split by what takes the space.
class DiskCard extends StatelessWidget {
  const DiskCard({super.key, required this.disk});

  final DiskSpace disk;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final usage = context.watch<DiskUsageBloc>().state;
    final colors = AppChartColors.of(context);
    final rest = disk.usedBytes - usage.knownBytes;
    return AppCard(
      padding: EdgeInsets.all(AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            CleanupStrings.diskTitle,
            style: AppTypography.section.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            CleanupStrings.diskUsage(
              formatBytes(disk.usedBytes),
              formatBytes(disk.totalBytes),
            ),
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.lg),
          AppSegmentedBar(
            total: disk.totalBytes,
            segments: [
              for (final part in DiskPart.values)
                AppBarSegment(
                  label: CleanupStrings.diskPart(part),
                  value: usage.parts[part],
                  valueLabel: switch (usage.parts[part]) {
                    final bytes? => formatBytes(bytes),
                    null when usage.measuring => CleanupStrings.measuring,
                    null => CleanupStrings.notMeasured,
                  },
                  color: colors[part.index],
                ),
              AppBarSegment(
                label: usage.measuring
                    ? CleanupStrings.diskMeasuringRest
                    : CleanupStrings.diskRest,
                value: rest < 0 ? 0 : rest,
                valueLabel: formatBytes(rest < 0 ? 0 : rest),
                color: c.textMuted,
              ),
              AppBarSegment(
                label: CleanupStrings.diskFreeLabel,
                // The track itself.
                value: null,
                valueLabel: formatBytes(disk.freeBytes),
                color: c.borderStrong,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
