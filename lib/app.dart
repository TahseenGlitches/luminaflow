import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';

/// LuminaFlow App Widget
class LuminaFlowApp extends ConsumerWidget {
  const LuminaFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'LuminaFlow',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      themeMode: themeState.themeMode,
      theme: AppTheme.lightTheme(seedColor: themeState.seedColor),
      darkTheme: AppTheme.darkTheme(seedColor: themeState.seedColor),
      builder: (context, child) {
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child!,
        );
      },
    );
  }
}
