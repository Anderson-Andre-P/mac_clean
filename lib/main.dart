import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/navigation/app_router.dart';
import 'core/access/disk_access_bloc.dart';
import 'core/dev_mode/dev_mode_bloc.dart';
import 'core/di/injection_container.dart';
import 'core/theme/mode/theme_mode_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  sl<ThemeModeBloc>().add(const ThemeModeStarted());
  sl<DevModeBloc>().add(const DevModeStarted());
  sl<DiskAccessBloc>().add(const DiskAccessChecked());
  runApp(App(router: AppRouter.create()));
}
