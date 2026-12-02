import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/theme_context.dart';
import '../app_button.dart';
import '../app_progress_bar.dart';

/// What a running task shows in [AppProgressDialog].
class AppProgress {
  const AppProgress({
    required this.title,
    required this.message,
    this.detail,
    this.value,
    this.cancelLabel,
    this.onCancel,
    this.cancelKey,
  });

  final String title;
  final String message;

  /// What was found or is being read right now.
  final String? detail;

  /// From 0 to 1; `null` when the end is unknown.
  final double? value;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final Key? cancelKey;
}

/// Covers [child] with a dialog while [progress] is not `null`. It belongs to
/// the page, not to the navigator: it comes and goes with the state, and the
/// sidebar stays usable.
class AppProgressDialog extends StatelessWidget {
  const AppProgressDialog({
    super.key,
    required this.progress,
    required this.child,
  });

  final AppProgress? progress;
  final Widget child;

  static const dialogKey = ValueKey('app-progress-dialog');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final progress = this.progress;
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeFocus(
            excluding: progress != null,
            child: ExcludeSemantics(excluding: progress != null, child: child),
          ),
        ),
        if (progress != null) ...[
          Positioned.fill(
            child: ModalBarrier(dismissible: false, color: c.scrim),
          ),
          Positioned.fill(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Container(
                    key: dialogKey,
                    constraints: BoxConstraints(
                      maxWidth: AppSizes.progressDialog,
                    ),
                    padding: EdgeInsets.all(AppSpacing.x2l),
                    decoration: BoxDecoration(
                      color: c.raised,
                      borderRadius: AppRadius.brLg,
                      border: Border.all(color: c.border),
                      boxShadow: context.shadows.elev2,
                    ),
                    child: _Content(progress: progress),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final detail = progress.detail;
    final value = progress.value;
    final cancelLabel = progress.cancelLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: AppSizes.heroIcon,
          child: CircularProgressIndicator(color: c.primary),
        ),
        SizedBox(height: AppSpacing.xl),
        Text(
          progress.title,
          textAlign: TextAlign.center,
          style: AppTypography.heading.copyWith(color: c.textPrimary),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          progress.message,
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(color: c.textSecondary),
        ),
        if (value != null) ...[
          SizedBox(height: AppSpacing.lg),
          AppProgressBar(value: value),
        ],
        if (detail != null) ...[
          SizedBox(height: AppSpacing.md),
          Text(
            detail,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(color: c.textPrimary),
          ),
        ],
        if (cancelLabel != null) ...[
          SizedBox(height: AppSpacing.x2l),
          AppButton(
            key: progress.cancelKey,
            label: cancelLabel,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.md,
            expanded: false,
            onPressed: progress.onCancel,
          ),
        ],
      ],
    );
  }
}
