import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_controller.dart';
import 'core/widgets/state_views.dart';

class RabtaApp extends ConsumerWidget {
  const RabtaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Rabta',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ref.watch(themeModeProvider),
    routerConfig: ref.watch(routerProvider),
  );
}

/// Shown when `flutterfire configure` has not been run yet.
class SetupRequiredApp extends StatelessWidget {
  const SetupRequiredApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rabta',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const Scaffold(
      body: EmptyState(
        icon: Icons.settings_outlined,
        title: 'Firebase setup needed',
        message:
            'Run "flutterfire configure" in the project folder, then restart '
            'the app. The README lists every step.',
      ),
    ),
  );
}
