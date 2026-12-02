import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Desktop page: centred content with a maximum width that scrolls as one —
/// [header], then a card with lazy rows — above a fixed [footer].
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.header = const [],
    this.itemCount = 0,
    this.itemBuilder,
    this.footer,
  }) : assert(itemCount == 0 || itemBuilder != null, 'Rows need a builder');

  final List<Widget> header;
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final c = context.colors;
      final margin = constraints.maxWidth < AppBreakpoints.stacked
          ? AppSpacing.lg
          : AppSpacing.x2l;
      final free = constraints.maxWidth - AppSizes.pageMaxWidth;
      final side = free / 2 > margin ? free / 2 : margin;
      final footer = this.footer;
      return Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, margin, side, 0),
                  sliver: SliverList.list(children: header),
                ),
                if (itemCount > 0)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    sliver: DecoratedSliver(
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: AppRadius.brLg,
                        border: Border.all(color: c.border),
                      ),
                      sliver: SliverList.separated(
                        itemCount: itemCount,
                        itemBuilder: (context, i) => Material(
                          type: MaterialType.transparency,
                          child: itemBuilder!(context, i),
                        ),
                        separatorBuilder: (_, _) => Divider(
                          height: AppSizes.hairline,
                          thickness: AppSizes.hairline,
                          color: c.border,
                        ),
                      ),
                    ),
                  ),
                SliverPadding(padding: EdgeInsets.only(bottom: margin)),
              ],
            ),
          ),
          if (footer != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.card,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: side,
                  vertical: AppSpacing.md,
                ),
                child: footer,
              ),
            ),
        ],
      );
    },
  );
}
