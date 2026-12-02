import 'package:material_ui/material_ui.dart';

import '../../../../core/access/disk_access_card.dart';
import '../../../../core/constants/strings/access_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/section_overline.dart';
import '../welcome_strings.dart';

/// First run: what the app promises, and the optional access.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onDone});

  final VoidCallback onDone;

  static const startKey = ValueKey('welcome-start');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: AppPage(
        header: [
          Text(
            WelcomeStrings.title,
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          Text(
            WelcomeStrings.subtitle,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.x2l),
          for (final point in WelcomeStrings.points) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: AppSizes.iconTopBar,
                  color: c.success,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    point,
                    style: AppTypography.body.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
          ],
          SizedBox(height: AppSpacing.lg),
          const SectionOverline(AccessStrings.title),
          SizedBox(height: AppSpacing.sm),
          const DiskAccessCard(),
        ],
        footer: AppButton(
          key: startKey,
          label: WelcomeStrings.start,
          onPressed: onDone,
        ),
      ),
    );
  }
}
