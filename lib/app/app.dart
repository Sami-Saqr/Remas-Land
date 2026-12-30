/// Root MaterialApp shell wiring [AppDependencies], [GoRouter], reactive
/// Light/Dark theme, and Arabic (RTL) / English (LTR) localization.
///
/// State source: [AppSettingsCubit].
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/di/app_dependencies.dart';
import 'package:remas_land/app/router/app_router.dart';
import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Root widget for Remas Land configured with BLoC DI, Material 3 theme, and GoRouter.
class RemasLandApp extends StatelessWidget {
  const RemasLandApp({
    required this.database,
    required this.sharedPreferences,
    this.supabaseClient,
    super.key,
  });

  final AppDatabase database;
  final SharedPreferences sharedPreferences;
  final SupabaseClient? supabaseClient;

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      database: database,
      sharedPreferences: sharedPreferences,
      supabaseClient: supabaseClient,
      child: const _RemasLandRouterApp(),
    );
  }
}

class _RemasLandRouterApp extends StatefulWidget {
  const _RemasLandRouterApp();

  @override
  State<_RemasLandRouterApp> createState() => _RemasLandRouterAppState();
}

class _RemasLandRouterAppState extends State<_RemasLandRouterApp> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      buildWhen: (prev, curr) =>
          prev.themeMode != curr.themeMode || prev.locale != curr.locale,
      builder: (context, settings) {
        return MaterialApp.router(
          title: AppStrings.forLanguageCode(settings.locale.languageCode)
              .brandName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: settings.locale,
          builder: (context, child) {
            final direction = settings.locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr;
            return AppStringsScope(
              locale: settings.locale,
              child: Directionality(
                textDirection: direction,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          routerConfig: _router,
        );
      },
    );
  }
}
