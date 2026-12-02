import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../application/cleanup_bloc.dart';
import '../cleanup_strings.dart';
import 'cleanup_title.dart';

/// What was moved, and what stayed and why.
class CleanupResultView extends StatelessWidget {
  const CleanupResultView({super.key, required this.state});

  final CleanupState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bloc = context.read<CleanupBloc>();
    final report = state.report;
    final movedAny = report != null && report.moved.isNotEmpty;
    final skipped = report?.skipped ?? const [];
    return Padding(
      padding: EdgeInsets.all(AppSpacing.x2l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CleanupTitle(CleanupStrings.resultTitle),
          AppCard(
            padding: EdgeInsets.all(AppSpacing.x2l),
            child: Row(
              children: [
                AppIconBox(
                  icon: movedAny ? Icons.check : Icons.info_outline,
                  tone: movedAny ? AppTone.success : AppTone.alert,
                  size: AppSizes.heroIcon,
                  circle: true,
                ),
                SizedBox(width: AppSpacing.x2l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movedAny
                            ? CleanupStrings.moved(
                                formatBytes(report.movedBytes),
                              )
                            : CleanupStrings.movedNothing,
                        style: AppTypography.title.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (movedAny) ...[
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          CleanupStrings.trashNote,
                          style: AppTypography.body.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xl),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          if (movedAny)
                            AppButton(
                              label: CleanupStrings.openTrash,
                              size: AppButtonSize.md,
                              expanded: false,
                              onPressed: () =>
                                  bloc.add(const CleanupTrashOpened()),
                            ),
                          if (state.items.isNotEmpty)
                            AppButton(
                              label: CleanupStrings.backToReview,
                              variant: AppButtonVariant.secondary,
                              size: AppButtonSize.md,
                              expanded: false,
                              onPressed: () =>
                                  bloc.add(const CleanupReviewReopened()),
                            ),
                          AppButton(
                            label: CleanupStrings.backHome,
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.md,
                            expanded: false,
                            onPressed: () => bloc.add(const CleanupClosed()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (skipped.isNotEmpty) ...[
            SizedBox(height: AppSpacing.x2l),
            Text(
              CleanupStrings.skippedTitle,
              style: AppTypography.section.copyWith(color: c.textPrimary),
            ),
            SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView.builder(
                itemCount: skipped.length,
                itemBuilder: (context, i) => Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          skipped[i].item.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          CleanupStrings.skipReason(skipped[i].reason),
                          style: AppTypography.body.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        formatBytes(skipped[i].item.sizeBytes),
                        style: AppTypography.label.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
