import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/access/disk_access_card.dart';
import '../../../../core/constants/strings/access_strings.dart';
import '../../../../core/dev_mode/dev_mode_bloc.dart';
import '../../../../core/folders/folder_list.dart';
import '../../../../core/folders/folders_bloc.dart';
import '../../../../core/l10n/language/language_bloc.dart';
import '../../../../core/limits/limits_bloc.dart';
import '../../../../core/limits/limits_store.dart';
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

  static List<(ThemeMode, String)> get _modes => [
    (ThemeMode.system, SettingsStrings.themeSystem),
    (ThemeMode.light, SettingsStrings.themeLight),
    (ThemeMode.dark, SettingsStrings.themeDark),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bloc = context.read<LimitsBloc>();
    final limits = context.watch<LimitsBloc>().state;
    final mode = context.select<ThemeModeBloc, ThemeMode>((b) => b.state.mode);

    return Scaffold(
      body: AppPage(
        header: [
          Text(
            SettingsStrings.title,
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(SettingsStrings.appearance),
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
          SectionOverline(SettingsStrings.language),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final language in AppLanguage.values)
                AppChip(
                  key: ValueKey(language),
                  label: SettingsStrings.languageName(language),
                  selected: context.watch<LanguageBloc>().state == language,
                  onSelected: (_) => context.read<LanguageBloc>().add(
                    LanguageChanged(language),
                  ),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(SettingsStrings.devMode),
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
          SectionOverline(SettingsStrings.limits),
          SizedBox(height: AppSpacing.sm),
          _LimitChoice(
            label: SettingsStrings.largeLabel,
            options: LimitsStore.largeOptions,
            selected: limits.largeMegabytes,
            text: SettingsStrings.megabytes,
            onSelected: (v) => bloc.add(LargeFileChanged(v)),
          ),
          SizedBox(height: AppSpacing.md),
          _LimitChoice(
            label: SettingsStrings.downloadLabel,
            options: LimitsStore.downloadOptions,
            selected: limits.oldDownloadDays,
            text: SettingsStrings.days,
            onSelected: (v) => bloc.add(OldDownloadChanged(v)),
          ),
          SizedBox(height: AppSpacing.md),
          _LimitChoice(
            label: SettingsStrings.idleLabel,
            options: LimitsStore.idleOptions,
            selected: limits.idleDays,
            text: SettingsStrings.days,
            onSelected: (v) => bloc.add(IdleDaysChanged(v)),
          ),
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(SettingsStrings.protectedFolders),
          SizedBox(height: AppSpacing.sm),
          Text(
            SettingsStrings.protectedHint,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
          const FolderListEditor(FolderList.protected),
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(AccessStrings.title),
          SizedBox(height: AppSpacing.sm),
          const DiskAccessCard(),
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(SettingsStrings.about),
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

class _LimitChoice extends StatelessWidget {
  const _LimitChoice({
    required this.label,
    required this.options,
    required this.selected,
    required this.text,
    required this.onSelected,
  });

  final String label;
  final List<int> options;
  final int selected;
  final String Function(int) text;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTypography.body.copyWith(color: context.colors.textPrimary),
      ),
      SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final option in options)
            AppChip(
              label: text(option),
              selected: option == selected,
              onSelected: (_) => onSelected(option),
            ),
        ],
      ),
    ],
  );
}
