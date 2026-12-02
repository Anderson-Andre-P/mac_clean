import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_localization.dart';
import '../core/access/disk_access_bloc.dart';
import '../core/dev_mode/dev_mode_bloc.dart';
import '../core/di/injection_container.dart';
import '../core/finder/finder_bloc.dart';
import '../core/folders/folders_bloc.dart';
import '../core/l10n/l10n.dart';
import '../core/l10n/language/language_bloc.dart';
import '../core/limits/limits_bloc.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/mode/theme_mode_bloc.dart';

/// Root widget: app-wide blocs, light/dark theme, language, router.
class App extends StatelessWidget {
  const App({super.key, required this.router});

  static const title = 'Mac Clean';

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ThemeModeBloc>.value(value: sl<ThemeModeBloc>()),
      BlocProvider<LanguageBloc>.value(value: sl<LanguageBloc>()),
      BlocProvider<DevModeBloc>.value(value: sl<DevModeBloc>()),
      BlocProvider<FoldersBloc>.value(value: sl<FoldersBloc>()),
      BlocProvider<FinderBloc>.value(value: sl<FinderBloc>()),
      BlocProvider<LimitsBloc>.value(value: sl<LimitsBloc>()),
      BlocProvider<DiskAccessBloc>.value(value: sl<DiskAccessBloc>()),
    ],
    // The design frame is the window itself, so tokens keep the design-system
    // numbers at any size: a desktop window shows more, not bigger, content.
    child: ScreenUtilPlusInit(
      designSize: MediaQuery.sizeOf(context),
      builder: (context, _) => BlocBuilder<ThemeModeBloc, ThemeModeState>(
        builder: (context, theme) => AppLocalization(
          builder: (context, locale) => MaterialApp.router(
            title: title,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: theme.mode,
            locale: locale,
            supportedLocales: L10n.supported,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
}
