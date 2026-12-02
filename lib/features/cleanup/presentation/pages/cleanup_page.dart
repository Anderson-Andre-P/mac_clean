import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/failure_strings.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/dialogs/app_progress_dialog.dart';
import '../../application/cleanup_bloc.dart';
import '../../application/disk_usage_bloc.dart';
import '../bloc/expanded_categories_bloc.dart';
import '../cleanup_keys.dart';
import '../cleanup_strings.dart';
import '../widgets/cleanup_home_view.dart';
import '../widgets/cleanup_result_view.dart';
import '../widgets/cleanup_review_view.dart';

/// The cleanup flow: one view per [CleanupStatus].
class CleanupPage extends StatelessWidget {
  const CleanupPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ExpandedCategoriesBloc(),
    child: Scaffold(
      body: BlocConsumer<CleanupBloc, CleanupState>(
        listenWhen: (before, after) =>
            before.status == CleanupStatus.cleaning &&
            after.status == CleanupStatus.done,
        listener: (context, _) =>
            context.read<DiskUsageBloc>().add(const DiskUsageRequested()),
        builder: (context, state) => AppProgressDialog(
          progress: _progress(context, state),
          child: switch (state.status) {
            CleanupStatus.idle ||
            CleanupStatus.scanning => CleanupHomeView(state: state),
            CleanupStatus.review ||
            CleanupStatus.cleaning => CleanupReviewView(state: state),
            CleanupStatus.done => CleanupResultView(state: state),
            CleanupStatus.failure => Center(
              child: AppErrorView(
                title: CleanupStrings.failureTitle,
                message: FailureStrings.of(state.failure),
                retryLabel: CleanupStrings.retry,
                onRetry: () => context.read<CleanupBloc>().add(
                  const CleanupScanRequested(),
                ),
                secondaryLabel: CleanupStrings.backHome,
                onSecondary: () =>
                    context.read<CleanupBloc>().add(const CleanupClosed()),
              ),
            ),
          },
        ),
      ),
    ),
  );

  static AppProgress? _progress(BuildContext context, CleanupState state) =>
      switch (state.status) {
        CleanupStatus.scanning => AppProgress(
          title: CleanupStrings.scanningTitle,
          message: CleanupStrings.scanningMessage,
          detail: CleanupStrings.foundSoFar(
            formatBytes(CleanupState.bytesOf(state.items)),
          ),
          cancelLabel: CleanupStrings.cancel,
          cancelKey: CleanupKeys.cancel,
          onCancel: () =>
              context.read<CleanupBloc>().add(const CleanupScanCancelled()),
        ),
        CleanupStatus.cleaning => AppProgress(
          title: CleanupStrings.cleaning,
          message: CleanupStrings.cleaningMessage,
        ),
        _ => null,
      };
}
