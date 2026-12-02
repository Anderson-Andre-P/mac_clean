import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// One part of [AppSegmentedBar]. A `null` [value] is still unknown: it only
/// shows in the legend.
class AppBarSegment {
  const AppBarSegment({
    required this.label,
    required this.value,
    required this.valueLabel,
    required this.color,
  });

  final String label;
  final int? value;
  final String valueLabel;
  final Color color;
}

/// A whole split into coloured parts, with a legend that names each one.
/// Parts that do not add up to [total] leave the track visible.
class AppSegmentedBar extends StatelessWidget {
  const AppSegmentedBar({
    super.key,
    required this.segments,
    required this.total,
  });

  final List<AppBarSegment> segments;
  final int total;

  static Key segmentKey(String label) => ValueKey('segment-$label');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sum = segments.fold(0, (sum, s) => sum + (s.value ?? 0));
    final whole = sum > total ? sum : total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: AppRadius.brSm,
          child: Container(
            height: AppSizes.segmentedBar,
            color: c.borderStrong,
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  for (final s in segments)
                    if ((s.value ?? 0) > 0)
                      Tooltip(
                        message: '${s.label} · ${s.valueLabel}',
                        child: Container(
                          key: segmentKey(s.label),
                          width: constraints.maxWidth * s.value! / whole,
                          decoration: BoxDecoration(
                            color: s.color,
                            // Gap of the surface colour between parts.
                            border: Border(
                              right: BorderSide(
                                color: c.card,
                                width: AppSizes.segmentGap,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.x2l,
          runSpacing: AppSpacing.md,
          children: [
            for (final s in segments)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSizes.legendMark,
                    height: AppSizes.legendMark,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: AppTypography.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                        Text(
                          s.valueLabel,
                          style: AppTypography.label.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
