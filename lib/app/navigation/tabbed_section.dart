import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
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

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          0,
        ),
        child: AppTabs(
          tabs: [for (final label in labels) AppTab(label: label)],
          selected: selected,
          onChanged: onSelected,
        ),
      ),
      Expanded(child: child),
    ],
  );
}
