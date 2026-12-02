import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/app_tabs.dart';

/// Section whose pages, possibly of different features, are tabs.
class TabbedSection extends StatelessWidget {
  const TabbedSection({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    required this.child,
  });

  /// Read on every build: the language may change.
  final List<String> Function() labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppPage.sideOf(constraints.maxWidth),
            vertical: AppSpacing.sm,
          ),
          child: AppTabs(
            tabs: [for (final label in labels()) AppTab(label: label)],
            selected: selected,
            onChanged: onSelected,
          ),
        ),
      ),
      Expanded(child: child),
    ],
  );
}
