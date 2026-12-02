import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/byte_size.dart';
import '../../../../core/widgets/dialogs/app_dialog.dart';
import '../../application/cleanup_bloc.dart';
import '../../domain/entities/clean_item.dart';
import '../cleanup_strings.dart';

/// Asks before moving [items]; every removal of the flow goes through here.
Future<void> confirmCleanup(
  BuildContext context,
  List<CleanItem> items, {
  bool allCaches = false,
}) async {
  final bloc = context.read<CleanupBloc>();
  final size = formatBytes(CleanupState.bytesOf(items));
  final message = CleanupStrings.confirmMessage(items.length, size);
  final confirmed = await AppDialog.confirm(
    context,
    title: allCaches
        ? CleanupStrings.confirmAllTitle(bloc.state.scope)
        : CleanupStrings.confirmTitle(size),
    message: allCaches
        ? '$message ${CleanupStrings.confirmAllNote(bloc.state.scope)}'
        : message,
    confirmLabel: CleanupStrings.confirm,
    icon: Icons.delete_outline,
  );
  if (confirmed) bloc.add(CleanupCleanConfirmed(items));
}
