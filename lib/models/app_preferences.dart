import 'package:flutter/widgets.dart';

enum AppThemePreference { dark, light, system }

/// Every interface language supported by the app.
///
/// [ptBr] is stored as `ptBr` and exposed as the `pt_BR` locale so Brazilian
/// Portuguese is never confused with generic Portuguese.
enum AppLanguage { en, tr, ru, es, fr, zh, ja, ptBr }

extension AppThemePreferenceStorage on AppThemePreference {
  String get storageValue => name;

  static AppThemePreference parse(String? value) {
    return AppThemePreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => AppThemePreference.dark,
    );
  }
}

extension AppLanguageInfo on AppLanguage {
  String get storageValue => name;

  String get languageCode => switch (this) {
    AppLanguage.en => 'en',
    AppLanguage.tr => 'tr',
    AppLanguage.ru => 'ru',
    AppLanguage.es => 'es',
    AppLanguage.fr => 'fr',
    AppLanguage.zh => 'zh',
    AppLanguage.ja => 'ja',
    AppLanguage.ptBr => 'pt',
  };

  String? get countryCode => this == AppLanguage.ptBr ? 'BR' : null;

  Locale get locale => Locale(languageCode, countryCode);

  /// Native language name shown in the language selector.
  String get nativeName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.tr => 'Türkçe',
    AppLanguage.ru => 'Русский',
    AppLanguage.es => 'Español',
    AppLanguage.fr => 'Français',
    AppLanguage.zh => '简体中文',
    AppLanguage.ja => '日本語',
    AppLanguage.ptBr => 'Português (Brasil)',
  };

  /// BCP-47 tag used for `intl` number and date formatting.
  String get localeName => switch (this) {
    AppLanguage.en => 'en_US',
    AppLanguage.tr => 'tr_TR',
    AppLanguage.ru => 'ru_RU',
    AppLanguage.es => 'es_ES',
    AppLanguage.fr => 'fr_FR',
    AppLanguage.zh => 'zh_CN',
    AppLanguage.ja => 'ja_JP',
    AppLanguage.ptBr => 'pt_BR',
  };

  static AppLanguage parse(String? value) {
    if (value == null) return AppLanguage.en;
    final normalized = value.trim().toLowerCase().replaceAll('_', '-');
    return AppLanguage.values.firstWhere(
      (language) =>
          language.name.toLowerCase() == normalized ||
          language.name.toLowerCase() == normalized.replaceAll('-', '') ||
          language.languageCode == normalized ||
          (language == AppLanguage.ptBr &&
              (normalized == 'pt-br' || normalized == 'pt')),
      orElse: () => AppLanguage.en,
    );
  }

  static AppLanguage fromLocale(Locale locale) {
    if (locale.languageCode == 'pt') return AppLanguage.ptBr;
    return AppLanguage.values.firstWhere(
      (language) => language.languageCode == locale.languageCode,
      orElse: () => AppLanguage.en,
    );
  }
}

class AppPreferences {
  const AppPreferences({
    this.theme = AppThemePreference.dark,
    this.language = AppLanguage.en,
    this.outputCurrencyCode = 'EUR',
    this.quickCurrencyCodes = defaultQuickCurrencyCodes,
  });

  static const List<String> defaultQuickCurrencyCodes = ['AZN', 'TRY', 'USD'];

  final AppThemePreference theme;
  final AppLanguage language;
  final String outputCurrencyCode;
  final List<String> quickCurrencyCodes;

  Map<String, Object?> toJson() => {
    'theme': theme.storageValue,
    'language': language.storageValue,
    'outputCurrency': outputCurrencyCode,
    'quickCurrencies': quickCurrencyCodes,
  };

  static AppPreferences fromJson(Object? value) {
    if (value is! Map) return const AppPreferences();
    final json = Map<String, Object?>.from(value);
    // `targetCurrency` is the version-1 key. Keep reading it so existing
    // installs retain their preferred output currency.
    final rawOutput = json['outputCurrency'] ?? json['targetCurrency'];
    final output = rawOutput is String ? rawOutput.trim().toUpperCase() : 'EUR';
    return AppPreferences(
      theme: AppThemePreferenceStorage.parse(json['theme'] as String?),
      language: AppLanguageInfo.parse(json['language'] as String?),
      outputCurrencyCode: output.isEmpty ? 'EUR' : output,
      quickCurrencyCodes: parseQuickCurrencyCodes(json['quickCurrencies']),
    );
  }

  static List<String> parseQuickCurrencyCodes(Object? raw) {
    final result = <String>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is! String) continue;
        final code = item.trim().toUpperCase();
        if (code.isEmpty || code.length > 10 || result.contains(code)) continue;
        result.add(code);
        if (result.length == 3) break;
      }
    }
    for (final fallback in defaultQuickCurrencyCodes) {
      if (result.length == 3) break;
      if (!result.contains(fallback)) {
        result.add(fallback);
      }
    }
    return List.unmodifiable(result);
  }
}
