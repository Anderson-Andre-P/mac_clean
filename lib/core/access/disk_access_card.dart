import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/strings/access_strings.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_button.dart';
import 'disk_access_bloc.dart';

/// Full Disk Access: what it is for, its status and how to allow it.
class DiskAccessCard extends StatelessWidget {
  const DiskAccessCard({super.key});

  static const openKey = ValueKey('access-open');
  static const checkKey = ValueKey('access-check');

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DiskAccessBloc>();
    final granted = context.select<DiskAccessBloc, bool>(
      (b) => b.state.granted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AccessStrings.hint,
          style: AppTypography.caption.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppBadge(
              label: granted ? AccessStrings.granted : AccessStrings.missing,
              tone: granted ? AppTone.success : AppTone.neutral,
            ),
            AppButton(
              key: openKey,
              label: AccessStrings.open,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.sm,
              expanded: false,
              onPressed: () => bloc.add(const DiskAccessSettingsOpened()),
            ),
            AppButton(
              key: checkKey,
              label: AccessStrings.check,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              expanded: false,
              onPressed: () => bloc.add(const DiskAccessChecked()),
            ),
          ],
        ),
      ],
    );
  }
}
