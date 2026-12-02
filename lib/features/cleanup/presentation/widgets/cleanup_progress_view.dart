import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_button.dart';
import '../../application/cleanup_bloc.dart';
import '../cleanup_keys.dart';
import '../cleanup_strings.dart';

/// Scanning (cancellable) or moving to the Trash.
class CleanupProgressView extends StatelessWidget {
  const CleanupProgressView({super.key, required this.state});

  final CleanupState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scanning = state.status == CleanupStatus.scanning;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: c.primary),
          SizedBox(height: AppSpacing.x2l),
          Text(
            scanning ? CleanupStrings.scanningTitle : CleanupStrings.cleaning,
            style: AppTypography.heading.copyWith(color: c.textPrimary),
          ),
          if (scanning) ...[
            SizedBox(height: AppSpacing.sm),
            Text(
              CleanupStrings.foundSoFar(
                formatBytes(CleanupState.bytesOf(state.items)),
              ),
              style: AppTypography.body.copyWith(color: c.textSecondary),
            ),
            SizedBox(height: AppSpacing.x2l),
            AppButton(
              key: CleanupKeys.cancel,
              label: CleanupStrings.cancel,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.md,
              expanded: false,
              onPressed: () =>
                  context.read<CleanupBloc>().add(const CleanupScanCancelled()),
            ),
          ],
        ],
      ),
    );
  }
}
