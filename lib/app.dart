import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/localization/app_strings.dart';
import 'package:vasool_pro/core/router/app_router.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/core/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class VasoolProApp extends ConsumerWidget {
  const VasoolProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);
    final locale = Locale(settings.locale);

    return MaterialApp.router(
  title: AppConstants.appName,
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: settings.themeMode,
  locale: locale,

  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],

  supportedLocales: const [
    Locale('ta'),
    Locale('en'),
  ],

  routerConfig: router,
);
  }
}

extension AppStringsLookup on BuildContext {
  AppStrings get l10n => AppStrings(Localizations.localeOf(this));
}
