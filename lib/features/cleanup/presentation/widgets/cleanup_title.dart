import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';

/// Title at the top of every view of the flow.
class CleanupTitle extends StatelessWidget {
  const CleanupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppSpacing.xl),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: AppTypography.display.copyWith(
          color: context.colors.textPrimary,
        ),
      ),
    ),
  );
}
