import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_state_views.dart';
import '../../application/cleanup_bloc.dart';
import '../bloc/expanded_categories_bloc.dart';
import '../cleanup_strings.dart';
import '../widgets/cleanup_home_view.dart';
import '../widgets/cleanup_progress_view.dart';
import '../widgets/cleanup_result_view.dart';
import '../widgets/cleanup_review_view.dart';

/// The cleanup flow: one view per [CleanupStatus].
class CleanupPage extends StatelessWidget {
  const CleanupPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ExpandedCategoriesBloc(),
    child: Scaffold(
      body: BlocBuilder<CleanupBloc, CleanupState>(
        builder: (context, state) => switch (state.status) {
          CleanupStatus.idle => CleanupHomeView(state: state),
          CleanupStatus.scanning ||
          CleanupStatus.cleaning => CleanupProgressView(state: state),
          CleanupStatus.review => CleanupReviewView(state: state),
          CleanupStatus.done => CleanupResultView(state: state),
          CleanupStatus.failure => Center(
            child: AppErrorView(
              title: CleanupStrings.failureTitle,
              message: state.failure?.message ?? '',
              retryLabel: CleanupStrings.retry,
              onRetry: () =>
                  context.read<CleanupBloc>().add(const CleanupScanRequested()),
              secondaryLabel: CleanupStrings.backHome,
              onSecondary: () =>
                  context.read<CleanupBloc>().add(const CleanupClosed()),
            ),
          ),
        },
      ),
    ),
  );
}
