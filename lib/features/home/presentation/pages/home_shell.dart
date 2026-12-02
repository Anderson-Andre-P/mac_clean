import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../home_strings.dart';

/// Window frame: sidebar plus the current section.
class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onSelected,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _sections = [
    (Icons.cleaning_services_outlined, HomeStrings.cleanup),
    (Icons.apps, HomeStrings.apps),
    (Icons.settings_outlined, HomeStrings.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: AppSizes.sidebar,
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: c.card,
              border: Border(right: BorderSide(color: c.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const AppIconBox(icon: Icons.delete_outline),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        HomeStrings.appName,
                        style: AppTypography.heading.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.x2l),
                for (final (i, (icon, label)) in _sections.indexed)
                  _NavItem(
                    icon: icon,
                    label: label,
                    selected: i == currentIndex,
                    onTap: () => onSelected(i),
                  ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.primary : c.textSecondary;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? c.primarySubtle : Colors.transparent,
          borderRadius: AppRadius.brMd,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(icon, size: AppSizes.iconTopBar, color: fg),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.label.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
