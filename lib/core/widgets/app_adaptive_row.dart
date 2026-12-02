import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// A row whose [trailing] drops below the [body] when there is no room for
/// both, so labels are never squeezed by buttons.
class AppAdaptiveRow extends StatelessWidget {
  const AppAdaptiveRow({
    super.key,
    required this.body,
    required this.trailing,
    this.leading,
    this.padding = EdgeInsets.zero,
  });

  final Widget? leading;
  final Widget body;
  final List<Widget> trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Larger text needs the stacked form earlier.
      final textScale = MediaQuery.textScalerOf(context).scale(1);
      final stacked = constraints.maxWidth < AppBreakpoints.stacked * textScale;
      final actions = Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final item in trailing)
            if (item is! AppRowColumn)
              item
            else if (!stacked)
              SizedBox(
                width: item.width * textScale,
                child: Align(
                  alignment: Alignment.centerRight,
                  heightFactor: 1,
                  child: item.child,
                ),
              )
            else
              ?item.child,
        ],
      );
      final leading = this.leading;
      return Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) ...[leading, SizedBox(width: AppSpacing.md)],
            Expanded(
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        body,
                        SizedBox(height: AppSpacing.sm),
                        actions,
                      ],
                    )
                  : body,
            ),
            if (!stacked) ...[SizedBox(width: AppSpacing.lg), actions],
          ],
        ),
      );
    },
  );
}

/// A trailing item with a fixed width, so it lines up with the same item of
/// the other rows. Without a [child] it still keeps its place.
class AppRowColumn extends StatelessWidget {
  const AppRowColumn({super.key, required this.width, this.child});

  final double width;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: width, child: child ?? const SizedBox.shrink());
}
