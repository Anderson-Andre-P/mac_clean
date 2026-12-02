import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/failure_strings.dart';
import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../application/apps_bloc.dart';
import '../apps_strings.dart';
import '../widgets/app_uninstall_view.dart';
import '../widgets/apps_list_view.dart';

class AppsPage extends StatelessWidget {
  const AppsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<AppsBloc, AppsState>(
      listenWhen: (before, after) =>
          after.notice != null && before.notice != after.notice,
      listener: (context, state) => _show(context, state.notice!),
      builder: (context, state) => switch (state.status) {
        AppsStatus.loading => const AppLoadingView(),
        AppsStatus.failure => Center(
          child: AppErrorView(
            title: AppsStrings.failureTitle,
            message: FailureStrings.of(state.failure),
            retryLabel: AppsStrings.reload,
            onRetry: () => context.read<AppsBloc>().add(const AppsStarted()),
          ),
        ),
        AppsStatus.ready => switch (state.opened) {
          final app? => AppUninstallView(app: app, state: state),
          null => AppsListView(state: state),
        },
      },
    ),
  );

  static void _show(BuildContext context, AppsNotice notice) {
    final report = notice.report;
    if (report == null) {
      AppSnackbar.error(context, FailureStrings.of(notice.failure));
      return;
    }
    final skipped = report.skipped;
    final description = skipped.isEmpty
        ? null
        : AppsStrings.skipped(skipped.length, skipped.first.$2);
    if (report.moved.isEmpty) {
      AppSnackbar.warning(
        context,
        AppsStrings.movedNothing,
        description: description,
      );
    } else {
      final title = AppsStrings.moved(formatBytes(report.movedBytes));
      skipped.isEmpty
          ? AppSnackbar.success(context, title)
          : AppSnackbar.warning(context, title, description: description);
    }
  }
}
