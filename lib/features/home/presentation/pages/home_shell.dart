import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/dev_mode/dev_mode_bloc.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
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

  static const _devIndex = 4;

  /// In the order of the router's branches.
  static List<(IconData, String)> get _sections => [
    (Icons.cleaning_services_outlined, HomeStrings.cleanup),
    (Icons.apps, HomeStrings.apps),
    (Icons.description_outlined, HomeStrings.files),
    (Icons.pie_chart_outline, HomeStrings.spaceMap),
    (Icons.code, HomeStrings.dev),
    (Icons.settings_outlined, HomeStrings.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final devMode = context.select<DevModeBloc, bool>((b) => b.state.enabled);
    final rail = MediaQuery.sizeOf(context).width < AppBreakpoints.rail;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: rail ? AppSizes.sidebarRail : AppSizes.sidebar,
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
                    const _Logo(),
                    if (!rail) ...[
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
                  ],
                ),
                SizedBox(height: AppSpacing.x2l),
                for (final (i, (icon, label)) in _sections.indexed)
                  if (i != _devIndex || devMode)
                    _NavItem(
                      icon: icon,
                      label: label,
                      rail: rail,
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

/// Same mark as the app icon.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.iconBox,
    height: AppSizes.iconBox,
    decoration: BoxDecoration(
      color: context.colors.primarySolid,
      borderRadius: AppRadius.brMd,
    ),
    child: Icon(
      Icons.delete,
      size: AppSizes.icon,
      color: context.colors.onPrimarySolid,
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.rail,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// Icon only; the label becomes a tooltip.
  final bool rail;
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
              child: rail
                  ? Tooltip(
                      message: label,
                      child: Icon(icon, size: AppSizes.iconTopBar, color: fg),
                    )
                  : Row(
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
