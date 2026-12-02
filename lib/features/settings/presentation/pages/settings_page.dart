import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/access/disk_access_card.dart';
import '../../../../core/constants/strings/access_strings.dart';
import '../../../../core/dev_mode/dev_mode_bloc.dart';
import '../../../../core/folders/folder_list.dart';
import '../../../../core/folders/folders_bloc.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/mode/theme_mode_bloc.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/section_overline.dart';
import '../settings_strings.dart';

/// Theme mode and app version.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _modes = [
    (ThemeMode.system, SettingsStrings.themeSystem),
    (ThemeMode.light, SettingsStrings.themeLight),
    (ThemeMode.dark, SettingsStrings.themeDark),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mode = context.select<ThemeModeBloc, ThemeMode>((b) => b.state.mode);

    return Scaffold(
      body: AppPage(
        header: [
          Text(
            SettingsStrings.title,
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.appearance),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (value, label) in _modes)
                AppChip(
                  label: label,
                  selected: mode == value,
                  onSelected: (_) => context.read<ThemeModeBloc>().add(
                    ThemeModeChanged(value),
                  ),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.devMode),
          SizedBox(height: AppSpacing.sm),
          AppSwitch(
            value: context.select<DevModeBloc, bool>((b) => b.state.enabled),
            label: SettingsStrings.devMode,
            onChanged: (enabled) => context.read<DevModeBloc>().add(
              DevModeChanged(enabled: enabled),
            ),
          ),
          Text(
            SettingsStrings.devModeHint,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.protectedFolders),
          SizedBox(height: AppSpacing.sm),
          Text(
            SettingsStrings.protectedHint,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
          const FolderListEditor(FolderList.protected),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(AccessStrings.title),
          SizedBox(height: AppSpacing.sm),
          const DiskAccessCard(),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.about),
          SizedBox(height: AppSpacing.md),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              return Text(
                info == null
                    ? ''
                    : SettingsStrings.version(info.version, info.buildNumber),
                style: AppTypography.body.copyWith(color: c.textSecondary),
              );
            },
          ),
        ],
      ),
    );
  }
}
