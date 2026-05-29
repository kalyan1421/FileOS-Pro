import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';

class FilmOsApp extends ConsumerWidget {
  const FilmOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final mode = ref.watch(themeModeProvider);

    // Resolve the effective brightness. AppColors is a global flag, so we
    // drive a single active ThemeData from the provider rather than handing
    // Flutter both theme + darkTheme.
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final isDark = switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };

    AppColors.setTheme(isDark ? Brightness.dark : Brightness.light);

    return MaterialApp.router(
      title: 'FilmOS Pro',
      debugShowCheckedModeBanner: false,
      theme: isDark ? AppTheme.dark : AppTheme.light,
      routerConfig: router,
    );
  }
}
