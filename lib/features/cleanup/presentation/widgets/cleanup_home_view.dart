import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../application/cleanup_bloc.dart';
import '../cleanup_keys.dart';
import '../cleanup_strings.dart';
import 'cleanup_title.dart';
import 'disk_card.dart';

class CleanupHomeView extends StatelessWidget {
  const CleanupHomeView({super.key, required this.state});

  final CleanupState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disk = state.disk;
    return AppPage(
      header: [
        CleanupTitle(CleanupStrings.homeTitle(state.scope)),
        if (disk != null) ...[
          DiskCard(disk: disk),
          SizedBox(height: AppSpacing.xl),
        ],
        AppCard(
          padding: EdgeInsets.all(AppSpacing.x2l),
          child: Row(
            children: [
              AppIconBox(
                icon: Icons.search,
                size: AppSizes.heroIcon,
                circle: true,
              ),
              SizedBox(width: AppSpacing.x2l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CleanupStrings.readyTitle,
                      style: AppTypography.heading.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      CleanupStrings.readyMessage(state.scope),
                      style: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    AppButton(
                      key: CleanupKeys.scan,
                      label: CleanupStrings.scan,
                      icon: Icons.search,
                      expanded: false,
                      onPressed: () => context.read<CleanupBloc>().add(
                        const CleanupScanRequested(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
