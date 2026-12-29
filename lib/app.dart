import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'models/app_preferences.dart';
import 'providers/asset_quotes_controller.dart';
import 'providers/calculator_controller.dart';
import 'providers/markets_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/motion.dart';

class CurrencyCalculatorApp extends StatelessWidget {
  const CurrencyCalculatorApp({
    super.key,
    required this.controller,
    required this.marketsController,
    required this.assetQuotesController,
  });

  final CalculatorController controller;
  final MarketsController marketsController;
  final AssetQuotesController assetQuotesController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CalculatorController>.value(value: controller),
        ChangeNotifierProvider<MarketsController>.value(
          value: marketsController,
        ),
        ChangeNotifierProvider<AssetQuotesController>.value(
          value: assetQuotesController,
        ),
      ],
      child: Selector<CalculatorController, (AppThemePreference, AppLanguage)>(
        selector: (_, state) => (state.theme, state.language),
        builder: (context, settings, _) {
          final (preference, language) = settings;
          return MaterialApp(
            title: 'Birimm',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeAnimationDuration: const Duration(milliseconds: 350),
            themeAnimationCurve: Curves.easeInOutCubicEmphasized,
            themeMode: switch (preference) {
              AppThemePreference.dark => ThemeMode.dark,
              AppThemePreference.light => ThemeMode.light,
              AppThemePreference.system => ThemeMode.system,
            },
            locale: Locale(language.languageCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => LocaleTransition(
              localeKey: language.languageCode,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
