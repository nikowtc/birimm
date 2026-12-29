import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/app_preferences.dart';

/// Typed, dependency-free copy for every Birimm interface language.
///
/// English is the authoritative key set. Every other table must contain the
/// same keys; [AppLocalizationsTest] asserts that invariant so a missing
/// translation cannot silently fall back to English.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('tr'),
    Locale('ru'),
    Locale('es'),
    Locale('fr'),
    Locale('zh'),
    Locale('ja'),
    Locale('pt', 'BR'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static AppLocalizations forLanguage(AppLanguage language) {
    return AppLocalizations(language.locale);
  }

  AppLanguage get language => AppLanguageInfo.fromLocale(locale);

  String _t(String key) {
    final table = _tables[language] ?? _tables[AppLanguage.en]!;
    return table[key] ?? _tables[AppLanguage.en]![key]!;
  }

  String _f(String key, Map<String, String> values) {
    var text = _t(key);
    for (final entry in values.entries) {
      text = text.replaceAll('{${entry.key}}', entry.value);
    }
    return text;
  }

  String _plural(String one, String many, int count) {
    final key = switch (language) {
      AppLanguage.ru => count % 10 == 1 && count % 100 != 11 ? one : many,
      AppLanguage.zh || AppLanguage.ja => many,
      _ => count == 1 ? one : many,
    };
    return _t(key);
  }

  String get localeName => language.localeName;

  String get decimalSeparator => switch (language) {
    AppLanguage.tr ||
    AppLanguage.ru ||
    AppLanguage.es ||
    AppLanguage.fr ||
    AppLanguage.ptBr => ',',
    _ => '.',
  };

  String get appName => AppInfo.appName;

  String get appTagline => _t('appTagline');

  String get appDescription => _t('appDescription');

  String get versionLabel => AppInfo.versionLabel;

  String get appVersion => AppInfo.version;

  String get appBuild => AppInfo.buildNumber;

  String get developerName => AppInfo.developer;

  String get navCalculator => _t('navCalculator');

  String get navMarkets => _t('navMarkets');

  String get navFavorites => _t('navFavorites');

  String get navHistory => _t('navHistory');

  String get navSettings => _t('navSettings');

  String get close => _t('close');

  String get cancel => _t('cancel');

  String get retry => _t('retry');

  String get refresh => _t('refresh');

  String get refreshAll => _t('refreshAll');

  String get updating => _t('updating');

  String get live => _t('live');

  String get cached => _t('cached');

  String get unavailable => _t('unavailable');

  String get updated => _t('updated');

  String get unknown => _t('unknown');

  String get loading => _t('loading');

  String get clearSearch => _t('clearSearch');

  String get save => _t('save');

  String get delete => _t('delete');

  String get remove => _t('remove');

  String get done => _t('done');

  String get back => _t('back');

  String get add => _t('add');

  String get viewDetails => _t('viewDetails');

  String get data => _t('data');

  String get rate => _t('rate');

  String get price => _t('price');

  String get fiat => _t('fiat');

  String get crypto => _t('crypto');

  String get fiatCurrencies => _t('fiatCurrencies');

  String get cryptoAssets => _t('cryptoAssets');

  String get searchCurrenciesHint => _t('searchCurrenciesHint');

  String get searchByHint => _t('searchByHint');

  String get searchAssetsHint => _t('searchAssetsHint');

  String get searchFiatHint => _t('searchFiatHint');

  String noCurrencyMatches(String query) =>
      _f('noCurrencyMatches', {'query': query});

  String get addToFavorites => _t('addToFavorites');

  String get removeFromFavorites => _t('removeFromFavorites');

  String get onlyFavorites => _t('onlyFavorites');

  String get removeRow => _t('removeRow');

  String get addRow => _t('addRow');

  String get clearRows => _t('clearRows');

  String get clearRowsTitle => _t('clearRowsTitle');

  String get clearRowsBody => _t('clearRowsBody');

  String get calculatorTitle => _t('calculatorTitle');

  String get calculatorSubtitle => _t('calculatorSubtitle');

  String get currenciesLabel => _t('currenciesLabel');

  String get amountHint => _t('amountHint');

  String get currency => _t('currency');

  String get outputCurrency => _t('outputCurrency');

  String get outputLabel => _t('outputLabel');

  String get inputsLabel => _t('inputsLabel');

  String get selectCurrency => _t('selectCurrency');

  String get selectOutputCurrency => _t('selectOutputCurrency');

  String get result => _t('result');

  String get resultEmpty => _t('resultEmpty');

  String get resultInvalid => _t('resultInvalid');

  String get conversionNote => _t('conversionNote');

  String get usdReferenceNote => _t('usdReferenceNote');

  String get saveToHistory => _t('saveToHistory');

  String get calculationSaved => _t('calculationSaved');

  String get calculationSaveFailed => _t('calculationSaveFailed');

  String get nothingToSave => _t('nothingToSave');

  String get invalidAmount => _t('invalidAmount');

  String get amountTooLarge => _t('amountTooLarge');

  String get resultTooLarge => _t('resultTooLarge');

  String errorNoRate(String code) => _f('errorNoRate', {'code': code});

  String unitRateLine(String from, String rate, String to) =>
      '1 $from = $rate $to';

  String rowEquivalent(String amount, String code) =>
      _f('rowEquivalent', {'amount': amount, 'code': code});

  String rowsSummary(int rows, int currencies) {
    final rowWord = _plural('rowOne', 'rowMany', rows);
    final currencyWord = _plural('currencyOne', 'currencyMany', currencies);
    return '$rows $rowWord · $currencies $currencyWord';
  }

  String get singleCurrency => _t('singleCurrency');

  String rowRateLabel(String code, String rate, String output) =>
      _f('rowRateLabel', {'code': code, 'rate': rate, 'output': output});

  String get ratesTitle => _t('ratesTitle');

  String get fiatRates => _t('fiatRates');

  String get cryptoPrices => _t('cryptoPrices');

  String get marketData => _t('marketData');

  String get exchangeRates => _t('exchangeRates');

  String get ratesAndData => _t('ratesAndData');

  String get refreshing => _t('refreshing');

  String snapshotSaved(String time) => _f('snapshotSaved', {'time': time});

  String get noRateSnapshot => _t('noRateSnapshot');

  String get rateSnapshot => _t('rateSnapshot');

  String providerTooltip(String provider, String time) => '$provider · $time';

  String get ratesUnavailable => _t('ratesUnavailable');

  String get ratesUpdateError => _t('ratesUpdateError');

  String get cachedRatesLoadError => _t('cachedRatesLoadError');

  String get preferencesLoadError => _t('preferencesLoadError');

  String get preferencesSaveError => _t('preferencesSaveError');

  String get favoritesLoadError => _t('favoritesLoadError');

  String get favoritesSaveError => _t('favoritesSaveError');

  String get historyLoadError => _t('historyLoadError');

  String get historySaveError => _t('historySaveError');

  String get linkOpenFailed => _t('linkOpenFailed');

  String get favoritesTitle => _t('favoritesTitle');

  String get favoritesSubtitle => _t('favoritesSubtitle');

  String get favoriteCurrencies => _t('favoriteCurrencies');

  String get noFavoritesTitle => _t('noFavoritesTitle');

  String get noFavoritesBody => _t('noFavoritesBody');

  String get noFavoriteCurrencies => _t('noFavoriteCurrencies');

  String get browseMarkets => _t('browseMarkets');

  String get addToCalculator => _t('addToCalculator');

  String addedCurrencyToCalculator(String code) =>
      _f('addedCurrencyToCalculator', {'code': code});

  String outputCurrencyChanged(String code) =>
      _f('outputCurrencyChanged', {'code': code});

  String get setAsOutput => _t('setAsOutput');

  String get noMarketQuote => _t('noMarketQuote');

  String get noRate => _t('noRate');

  String favoriteCount(int count) =>
      '$count ${_plural('favoriteOne', 'favoriteMany', count)}';

  String get favoritePricesNote => _t('favoritePricesNote');

  String get historyTitle => _t('historyTitle');

  String get historySubtitle => _t('historySubtitle');

  String get historyEmptyTitle => _t('historyEmptyTitle');

  String get historyEmptyBody => _t('historyEmptyBody');

  String get goToCalculator => _t('goToCalculator');

  String get clearHistory => _t('clearHistory');

  String get clearHistoryTitle => _t('clearHistoryTitle');

  String clearHistoryBody(int count) => _f(
    count == 1 ? 'clearHistoryBodyOne' : 'clearHistoryBodyMany',
    {'count': '$count'},
  );

  String get clearHistoryConfirm => _t('clearHistoryConfirm');

  String get historyCleared => _t('historyCleared');

  String historyEntries(int count) =>
      '$count ${_plural('historyOne', 'historyMany', count)}';

  String get storedResult => _t('storedResult');

  String get currentResult => _t('currentResult');

  String storedResultNote(String time) =>
      _f('storedResultNote', {'time': time});

  String get currentResultNote => _t('currentResultNote');

  String get restoreToCalculator => _t('restoreToCalculator');

  String get restoredToCalculator => _t('restoredToCalculator');

  String get deleteEntry => _t('deleteEntry');

  String get entryDeleted => _t('entryDeleted');

  String get savedWithLiveRates => _t('savedWithLiveRates');

  String get savedWithCachedRates => _t('savedWithCachedRates');

  String get savedWithUnavailableRates => _t('savedWithUnavailableRates');

  String get calculationDetails => _t('calculationDetails');

  String get currentRatesUnavailable => _t('currentRatesUnavailable');

  String get historyRateSnapshotNote => _t('historyRateSnapshotNote');

  String get marketsTitle => _t('marketsTitle');

  String get marketsSubtitle => _t('marketsSubtitle');

  String get cryptoMarkets => _t('cryptoMarkets');

  String get fiatMarkets => _t('fiatMarkets');

  String get assetsTab => _t('assetsTab');

  String assetsLoaded(int count) => _f('assetsLoaded', {
    'count': '$count',
    'word': _plural('assetOne', 'assetMany', count),
  });

  String currenciesLoaded(int count) => _f('currenciesLoaded', {
    'count': '$count',
    'word': _plural('currencyOne', 'currencyMany', count),
  });

  String get filter => _t('filter');

  String get filterAll => _t('filterAll');

  String get filterTop100 => _t('filterTop100');

  String get filterPopular => _t('filterPopular');

  String get filterGainers => _t('filterGainers');

  String get filterLosers => _t('filterLosers');

  String get filterFavorites => _t('filterFavorites');

  String get sortBy => _t('sortBy');

  String get sortMarketCap => _t('sortMarketCap');

  String get sortPrice => _t('sortPrice');

  String get sortChange => _t('sortChange');

  String get sortName => _t('sortName');

  String get sortRate => _t('sortRate');

  String get ascending => _t('ascending');

  String get descending => _t('descending');

  String get loadMore => _t('loadMore');

  String get loadingMore => _t('loadingMore');

  String get marketUnavailableTitle => _t('marketUnavailableTitle');

  String get marketUnavailableBody => _t('marketUnavailableBody');

  String get marketEmpty => _t('marketEmpty');

  String get marketRefreshError => _t('marketRefreshError');

  String marketCachedNote(String time) =>
      _f('marketCachedNote', {'time': time});

  String get marketPricesInOutput => _t('marketPricesInOutput');

  String get marketPricesInUsd => _t('marketPricesInUsd');

  String get marketDataDisclaimer => _t('marketDataDisclaimer');

  String get marketsDataBy => _t('marketsDataBy');

  String get noMarketMatches => _t('noMarketMatches');

  String get noFavoriteAssets => _t('noFavoriteAssets');

  String searchLoadedOnly(int count) =>
      _f('searchLoadedOnly', {'count': '$count'});

  String referenceEquivalent(String amount, String reference, String code) =>
      _f('referenceEquivalent', {
        'amount': amount,
        'reference': reference,
        'code': code,
      });

  String inverseEquivalent(String amount, String code, String reference) => _f(
    'inverseEquivalent',
    {'amount': amount, 'code': code, 'reference': reference},
  );

  String get filterNoResults => _t('filterNoResults');

  String get marketCap => _t('marketCap');

  String get volume24h => _t('volume24h');

  String get change24h => _t('change24h');

  String get high => _t('high');

  String get low => _t('low');

  String get periodChange => _t('periodChange');

  String chartTitle(String name) => _f('chartTitle', {'name': name});

  String get chartLoading => _t('chartLoading');

  String get chartUnavailable => _t('chartUnavailable');

  String get chartCachedNote => _t('chartCachedNote');

  String get chartError => _t('chartError');

  String get chartRetry => _t('chartRetry');

  String get chartRange => _t('chartRange');

  String get chart24h => _t('chart24h');

  String get chart7d => _t('chart7d');

  String get chart30d => _t('chart30d');

  String get chartUsdNote => _t('chartUsdNote');

  String get viewChart => _t('viewChart');

  String get referenceCurrency => _t('referenceCurrency');

  String get selectReference => _t('selectReference');

  String fiatReferenceNote(String reference) =>
      _f('fiatReferenceNote', {'reference': reference});

  String get fiatRateListNote => _t('fiatRateListNote');

  String get noFiatRates => _t('noFiatRates');

  String get fiatMarketStatus => _t('fiatMarketStatus');

  String get selectOutputOrRow => _t('selectOutputOrRow');

  String get settingsTitle => _t('settingsTitle');

  String get settingsSubtitle => _t('settingsSubtitle');

  String get preferencesTitle => _t('preferencesTitle');

  String get appearance => _t('appearance');

  String get appearanceDescription => _t('appearanceDescription');

  String get themeDark => _t('themeDark');

  String get themeLight => _t('themeLight');

  String get themeSystem => _t('themeSystem');

  /// The translated word for "Language", used as a settings section title.
  ///
  /// Do not confuse this with [AppLanguageInfo.language] / the selected
  /// [AppLanguage], which is exposed by the [language] getter above and is used
  /// for table lookups and `languageCode`.
  String get languageLabel => _t('language');

  String get languageDescription => _t('languageDescription');

  String get settingsOutputDescription => _t('settingsOutputDescription');

  String get settingsRatesDescription => _t('settingsRatesDescription');

  String get marketOverview => _t('marketOverview');

  String get english => 'English';

  String get turkish => 'Türkçe';

  String get storage => _t('storage');

  String get storageDescription => _t('storageDescription');

  String favoritesSaved(int count) =>
      '$count ${_plural('favoritesSavedOne', 'favoritesSavedMany', count)}';

  String historySaved(int count) =>
      '$count ${_plural('historySavedOne', 'historySavedMany', count)}';

  String get attribution => _t('attribution');

  String get fiatDataBy => _t('fiatDataBy');

  String get cryptoDataBy => _t('cryptoDataBy');

  String get dataDescription => _t('dataDescription');

  String get about => _t('about');

  String get aboutBody => _t('aboutBody');

  String get closeSettings => _t('closeSettings');

  // ---------------------------------------------------------------------------
  // Quick Conversion
  // ---------------------------------------------------------------------------

  String get quickTitle => _t('quickTitle');

  String get quickSubtitle => _t('quickSubtitle');

  String get quickTab => _t('quickTab');

  String get advancedTab => _t('advancedTab');

  String get quickCardTitle => _t('quickCardTitle');

  String get quickAmountLabel => _t('quickAmountLabel');

  String get quickFrom => _t('quickFrom');

  String get quickTo => _t('quickTo');

  String get quickSwap => _t('quickSwap');

  String get quickResultLabel => _t('quickResultLabel');

  String quickRateLine(String from, String rate, String to) =>
      _f('quickRateLine', {'from': from, 'rate': rate, 'to': to});

  String get quickParseLabel => _t('quickParseLabel');

  String get quickParseHint => _t('quickParseHint');

  String get quickParseExamples => _t('quickParseExamples');

  String get quickParseInvalid => _t('quickParseInvalid');

  String quickParseAmbiguous(String tokens) =>
      _f('quickParseAmbiguous', {'tokens': tokens});

  String get quickRecent => _t('quickRecent');

  String get quickNoRecent => _t('quickNoRecent');

  String get quickClearRecent => _t('quickClearRecent');

  String get quickUseInCalculator => _t('quickUseInCalculator');

  String get quickGold => _t('quickGold');

  String get quickSilver => _t('quickSilver');

  String get quickMetals => _t('quickMetals');

  String get quickGram => _t('quickGram');

  String get quickPerGram => _t('quickPerGram');

  String get quickNoRate => _t('quickNoRate');

  String get quickSelectPrompt => _t('quickSelectPrompt');

  String get quickEquivalent => _t('quickEquivalent');

  String get quickFavorites => _t('quickFavorites');

  String get quickExampleOne => _t('quickExampleOne');

  String get quickExampleTwo => _t('quickExampleTwo');

  String get quickExampleThree => _t('quickExampleThree');

  String get quickAddedToCalculator => _t('quickAddedToCalculator');

  String get swapCurrencies => _t('quickSwap');

  String get copy => _t('copy');

  String get copyDone => _t('copyDone');

  // ---------------------------------------------------------------------------
  // Stocks, metals, and indices
  // ---------------------------------------------------------------------------

  String get assetsTitle => _t('assetsTitle');

  String get assetsSubtitle => _t('assetsSubtitle');

  String get assetSearchHint => _t('assetSearchHint');

  String get assetDelayNote => _t('assetDelayNote');

  String get assetSourceBy => _t('assetSourceBy');

  String get assetUnavailableTitle => _t('assetUnavailableTitle');

  String get assetUnavailableBody => _t('assetUnavailableBody');

  String assetCachedNote(String time) => _f('assetCachedNote', {'time': time});

  String get assetRefreshError => _t('assetRefreshError');

  String get assetPrice => _t('assetPrice');

  String get assetChange => _t('assetChange');

  String get assetPreviousClose => _t('assetPreviousClose');

  String get assetMarketTime => _t('assetMarketTime');

  String get assetExchange => _t('assetExchange');

  String get assetCurrency => _t('assetCurrency');

  String get assetUseInQuick => _t('assetUseInQuick');

  String get assetNoMatches => _t('assetNoMatches');

  String get assetDataProviderNote => _t('assetDataProviderNote');

  String get assetQuoteDelayed => _t('assetQuoteDelayed');

  String get assetQuoteUnavailable => _t('assetQuoteUnavailable');

  String get assetSectionMetals => _t('assetSectionMetals');

  String get assetSectionIndices => _t('assetSectionIndices');

  String get assetSectionStocks => _t('assetSectionStocks');

  String get assetPerGram => _t('assetPerGram');

  String get assetPerOunce => _t('assetPerOunce');

  String get assetRefresh => _t('assetRefresh');

  // ---------------------------------------------------------------------------
  // About, licensing, and privacy
  // ---------------------------------------------------------------------------

  String get aboutDeveloper => _t('aboutDeveloper');

  String get developedBy => _t('developedBy');

  String get versionLabelShort => _t('versionLabelShort');

  String get buildLabel => _t('buildLabel');

  String get website => _t('website');

  String get repository => _t('repository');

  String get dataSources => _t('dataSources');

  String get privacy => _t('privacy');

  String get privacyBody => _t('privacyBody');

  String get viewRepository => _t('viewRepository');

  String get marketDataByYahoo => _t('marketDataByYahoo');

  String get brandAssets => _t('brandAssets');

  String get searchTry => _t('searchTry');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (supported) =>
          supported.languageCode == locale.languageCode &&
          (supported.countryCode == null ||
              supported.countryCode == locale.countryCode ||
              locale.countryCode == null),
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

const Map<AppLanguage, Map<String, String>> _tables = {
  AppLanguage.en: {
    'appTagline': 'Add up the world in one clear total.',
    'appDescription':
        'A quiet, calculator-first mixed-currency app. Fiat, crypto, stocks, '
        'metals, and indices are added through one USD reference.',
    'navCalculator': 'Calculate',
    'navMarkets': 'Markets',
    'navFavorites': 'Favorites',
    'navHistory': 'History',
    'navSettings': 'Settings',
    'close': 'Close',
    'cancel': 'Cancel',
    'retry': 'Retry',
    'refresh': 'Refresh',
    'refreshAll': 'Refresh all data',
    'updating': 'Updating',
    'live': 'Live',
    'cached': 'Cached',
    'unavailable': 'Unavailable',
    'updated': 'Updated',
    'unknown': 'Unknown',
    'loading': 'Loading…',
    'clearSearch': 'Clear search',
    'save': 'Save',
    'delete': 'Delete',
    'remove': 'Remove',
    'done': 'Done',
    'back': 'Back',
    'add': 'Add',
    'viewDetails': 'View details',
    'data': 'Data',
    'rate': 'Rate',
    'price': 'Price',
    'fiat': 'Fiat',
    'crypto': 'Crypto',
    'fiatCurrencies': 'Fiat currencies',
    'cryptoAssets': 'Crypto assets',
    'searchCurrenciesHint': 'Search currencies and crypto',
    'searchByHint': 'Search by code, name, symbol, or alias.',
    'searchAssetsHint': 'Search assets',
    'searchFiatHint': 'Search fiat currencies',
    'noCurrencyMatches': 'No currency matches “{query}”.',
    'addToFavorites': 'Add to favorites',
    'removeFromFavorites': 'Remove from favorites',
    'onlyFavorites': 'Favorites only',
    'removeRow': 'Remove row',
    'addRow': 'Add row',
    'clearRows': 'Clear rows',
    'clearRowsTitle': 'Clear all rows?',
    'clearRowsBody':
        'Amounts in the calculation are cleared. History is not affected.',
    'calculatorTitle': 'Calculate',
    'calculatorSubtitle': 'Every row is converted through USD, then added in one output currency.',
    'currenciesLabel': 'Currencies',
    'amountHint': 'Amount',
    'currency': 'Currency',
    'outputCurrency': 'Output currency',
    'outputLabel': 'Output',
    'inputsLabel': 'Inputs',
    'selectCurrency': 'Select currency',
    'selectOutputCurrency': 'Select output currency',
    'result': 'Result',
    'resultEmpty': 'Enter an amount to begin.',
    'resultInvalid': 'Fix the highlighted row.',
    'conversionNote': 'All rows are converted to USD first. Raw currencies are never added together.',
    'usdReferenceNote': 'USD is the single reference for every rate.',
    'saveToHistory': 'Save to history',
    'calculationSaved': 'Calculation saved to history.',
    'calculationSaveFailed': 'The calculation could not be saved to history.',
    'nothingToSave': 'Enter a valid amount before saving.',
    'invalidAmount': 'Enter a valid number.',
    'amountTooLarge': 'The amount is too large.',
    'resultTooLarge': 'The result is too large to calculate.',
    'errorNoRate': 'No rate is available for {code}.',
    'rowEquivalent': '≈ {amount} {code} equivalent',
    'rowOne': 'row',
    'rowMany': 'rows',
    'currencyOne': 'currency',
    'currencyMany': 'currencies',
    'singleCurrency': 'Single currency',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Rates',
    'fiatRates': 'Fiat rates',
    'cryptoPrices': 'Crypto prices',
    'marketData': 'Market data',
    'exchangeRates': 'Exchange rates',
    'ratesAndData': 'Rates and data',
    'refreshing': 'Refreshing…',
    'snapshotSaved': 'Latest snapshot: {time}. Cached for offline use.',
    'noRateSnapshot': 'No rate snapshot is available yet.',
    'rateSnapshot': 'Rate snapshot',
    'ratesUnavailable':
        'Rates are unavailable. Missing rates are never estimated.',
    'ratesUpdateError': 'Could not update rates. Existing data was kept.',
    'cachedRatesLoadError': 'Cached rates could not be loaded.',
    'preferencesLoadError': 'Local preferences could not be loaded.',
    'preferencesSaveError': 'Preferences could not be saved locally.',
    'favoritesLoadError': 'Favorites could not be loaded.',
    'favoritesSaveError': 'Favorites could not be saved locally.',
    'historyLoadError': 'Calculation history could not be loaded.',
    'historySaveError': 'Calculation history could not be saved locally.',
    'linkOpenFailed': 'The link could not be opened.',
    'favoritesTitle': 'Favorites',
    'favoritesSubtitle':
        'Your fiat and crypto go-tos, with current rates and prices.',
    'favoriteCurrencies': 'Favorite assets',
    'noFavoritesTitle': 'No favorites yet.',
    'noFavoritesBody': 'Star an asset in Markets or in the currency picker.',
    'noFavoriteCurrencies': 'Star a currency in the picker to keep it here.',
    'browseMarkets': 'Browse markets',
    'addToCalculator': 'Add to calculator',
    'addedCurrencyToCalculator': '{code} was added as a calculator row.',
    'outputCurrencyChanged': 'Output currency set to {code}.',
    'setAsOutput': 'Set as output',
    'noMarketQuote': 'No market price',
    'noRate': 'No rate',
    'favoriteOne': 'favorite',
    'favoriteMany': 'favorites',
    'favoritePricesNote':
        'Crypto changes are 24h; fiat rows do not show a change.',
    'historyTitle': 'History',
    'historySubtitle': 'Saved calculations and the rate snapshot they used.',
    'historyEmptyTitle': 'No saved calculations yet.',
    'historyEmptyBody': 'Save a result from the calculator and reopen it here.',
    'goToCalculator': 'Go to calculator',
    'clearHistory': 'Clear history',
    'clearHistoryTitle': 'Clear all history?',
    'clearHistoryBodyOne':
        '1 saved calculation will be permanently removed from this device. '
        'This cannot be undone.',
    'clearHistoryBodyMany':
        '{count} saved calculations will be permanently removed from this '
        'device. This cannot be undone.',
    'clearHistoryConfirm': 'Delete everything',
    'historyCleared': 'History cleared.',
    'historyOne': 'calculation',
    'historyMany': 'calculations',
    'storedResult': 'Stored result',
    'currentResult': 'Current result',
    'storedResultNote': 'Calculated with the rates saved at {time}.',
    'currentResultNote': 'Recalculated with the rates available right now.',
    'restoreToCalculator': 'Restore to calculator',
    'restoredToCalculator': 'Calculation restored.',
    'deleteEntry': 'Delete entry',
    'entryDeleted': 'Entry deleted.',
    'savedWithLiveRates': 'Saved with live rates',
    'savedWithCachedRates': 'Saved with cached rates',
    'savedWithUnavailableRates': 'No rate snapshot',
    'calculationDetails': 'Calculation details',
    'currentRatesUnavailable':
        'This cannot be recalculated with current rates.',
    'historyRateSnapshotNote': 'The stored result does not change; the current result uses live rates.',
    'marketsTitle': 'Markets',
    'marketsSubtitle':
        'Crypto, fiat, metals, stocks, and indices with explicit sources.',
    'cryptoMarkets': 'Crypto',
    'fiatMarkets': 'Fiat',
    'assetsTab': 'Stocks & metals',
    'assetsLoaded': '{count} {word} loaded',
    'assetOne': 'asset',
    'assetMany': 'assets',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Filter',
    'filterAll': 'All',
    'filterTop100': 'Top 100',
    'filterPopular': 'Popular',
    'filterGainers': 'Gainers',
    'filterLosers': 'Losers',
    'filterFavorites': 'Favorites only',
    'sortBy': 'Sort',
    'sortMarketCap': 'Market cap',
    'sortPrice': 'Price',
    'sortChange': '24h change',
    'sortName': 'Name',
    'sortRate': 'Rate',
    'ascending': 'Ascending',
    'descending': 'Descending',
    'loadMore': 'Load more',
    'loadingMore': 'Loading more…',
    'marketUnavailableTitle': 'Market data is unavailable.',
    'marketUnavailableBody':
        'Could not connect and no cache exists. Prices are never invented.',
    'marketEmpty': 'The provider returned no usable market prices.',
    'marketRefreshError':
        'The market refresh failed. Existing prices remain visible.',
    'marketCachedNote': 'Showing cached prices from {time}.',
    'marketPricesInOutput': 'Prices are shown in the selected output currency.',
    'marketPricesInUsd':
        'The output rate is unavailable; prices are shown in USD.',
    'marketDataDisclaimer':
        'Market data is indicative and is not financial advice.',
    'marketsDataBy': 'Data by CoinGecko',
    'noMarketMatches': 'No assets match these filters.',
    'noFavoriteAssets':
        'No favorite crypto assets yet. Star an asset to keep it here.',
    'searchLoadedOnly':
        'Search covers the {count} loaded assets. Load more to reach the rest.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Nothing matches this filter.',
    'marketCap': 'Market cap',
    'volume24h': '24h volume',
    'change24h': '24h',
    'high': 'High',
    'low': 'Low',
    'periodChange': 'Period change',
    'chartTitle': '{name} price chart',
    'chartLoading': 'Loading chart…',
    'chartUnavailable': 'Chart data is unavailable for this range.',
    'chartCachedNote': 'Showing a cached chart.',
    'chartError': 'The chart could not be updated.',
    'chartRetry': 'Retry chart',
    'chartRange': 'Range',
    'chart24h': '24h',
    'chart7d': '7d',
    'chart30d': '30d',
    'chartUsdNote': 'Chart prices are shown in USD from CoinGecko.',
    'viewChart': 'View chart',
    'referenceCurrency': 'Reference currency',
    'selectReference': 'Select reference currency',
    'fiatReferenceNote': 'Values are shown as the amount per 1 {reference}.',
    'fiatRateListNote':
        'Fiat rates are daily provider data; no 24h change is shown.',
    'noFiatRates': 'No fiat rates are available for this reference.',
    'fiatMarketStatus': 'Fiat rates by ExchangeRate-API',
    'selectOutputOrRow':
        'Add as a calculator row or use it as the output currency.',
    'settingsTitle': 'Settings',
    'settingsSubtitle': 'Appearance, language, rates, data, and attribution.',
    'preferencesTitle': 'Preferences',
    'appearance': 'Appearance',
    'appearanceDescription':
        'Dark is the default. The light theme keeps the same quiet palette.',
    'themeDark': 'Dark',
    'themeLight': 'Light',
    'themeSystem': 'System',
    'language': 'Language',
    'languageDescription':
        'The interface is available in eight languages. Currency search also '
        'understands localized names, ISO codes, symbols, and aliases.',
    'settingsOutputDescription':
        'Every total is expressed in this currency. Market prices follow it '
        'when a rate is available.',
    'settingsRatesDescription':
        'Live and cached snapshots are labeled separately. Refreshing updates '
        'fiat, crypto, and market pages together.',
    'marketOverview': 'Market overview',
    'storage': 'Storage',
    'storageDescription':
        'Preferences, favorites, quick conversions, and history stay on this '
        'device. Rate and market snapshots are cached for offline use.',
    'favoritesSavedOne': 'favorite saved',
    'favoritesSavedMany': 'favorites saved',
    'historySavedOne': 'calculation saved',
    'historySavedMany': 'calculations saved',
    'attribution': 'Attribution',
    'fiatDataBy': 'Fiat data by',
    'cryptoDataBy': 'crypto data by',
    'dataDescription':
        'Rates are indicative and not financial advice. Providers are '
        'independent; Birimm is not affiliated with them.',
    'about': 'About Birimm',
    'aboutBody':
        'Birimm is a quiet tool for reducing mixed-currency arithmetic to one '
        'clear total. Fiat, crypto, stocks, metals, and indices are converted '
        'through the same USD reference; missing rates are never invented.',
    'closeSettings': 'Close settings',
    'quickTitle': 'Quick conversion',
    'quickSubtitle':
        'One amount, two assets, one immediate answer. The full row calculator '
        'is one tap away.',
    'quickTab': 'Quick',
    'advancedTab': 'Advanced',
    'quickCardTitle': 'Convert',
    'quickAmountLabel': 'Amount',
    'quickFrom': 'From',
    'quickTo': 'To',
    'quickSwap': 'Swap currencies',
    'quickResultLabel': 'Converted amount',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Type a conversion',
    'quickParseHint': 'e.g. 100 USD to EUR',
    'quickParseExamples': 'Try “5 manat kaç TL” or “10 gram gold to AZN”.',
    'quickParseInvalid':
        'Could not read that conversion. Include an amount and two assets, '
        'for example “100 USD to EUR”.',
    'quickParseAmbiguous':
        '“{tokens}” matches more than one asset. Choose one from the pickers.',
    'quickRecent': 'Recent conversions',
    'quickNoRecent': 'Your recent conversions will appear here.',
    'quickClearRecent': 'Clear recent conversions',
    'quickUseInCalculator': 'Use in advanced calculator',
    'quickGold': 'Gold',
    'quickSilver': 'Silver',
    'quickMetals': 'Metals',
    'quickGram': 'gram',
    'quickPerGram': 'per gram',
    'quickNoRate':
        'A rate is missing for this conversion. No estimate is shown.',
    'quickSelectPrompt': 'Choose the source and target assets.',
    'quickEquivalent': 'Converted through the USD reference.',
    'quickFavorites': 'Favorites',
    'quickExampleOne': '5 AZN to TRY',
    'quickExampleTwo': '100 USD to EUR',
    'quickExampleThree': '10 gram gold to AZN',
    'quickAddedToCalculator':
        'The conversion was added to the advanced calculator.',
    'copy': 'Copy',
    'copyDone': 'Copied.',
    'assetsTitle': 'Stocks & metals',
    'assetsSubtitle':
        'Major international stocks, BIST companies, metals, and indices.',
    'assetSearchHint': 'Search by name, ticker, exchange, or index',
    'assetDelayNote':
        'Quotes may be delayed. Timestamps are shown with every price; no '
        'value is estimated.',
    'assetSourceBy': 'Quotes by Yahoo Finance',
    'assetUnavailableTitle': 'Asset quotes are unavailable.',
    'assetUnavailableBody':
        'The quote provider could not be reached and no cache exists. No '
        'placeholder prices are shown.',
    'assetCachedNote': 'Showing cached asset quotes from {time}.',
    'assetRefreshError':
        'Asset quotes could not be refreshed. Existing quotes were kept.',
    'assetPrice': 'Price',
    'assetChange': 'Change',
    'assetPreviousClose': 'Previous close',
    'assetMarketTime': 'Quote time',
    'assetExchange': 'Exchange',
    'assetCurrency': 'Quote currency',
    'assetUseInQuick': 'Convert in Quick',
    'assetNoMatches': 'No assets match this search.',
    'assetDataProviderNote':
        'Asset data is provided by Yahoo Finance for personal, non-commercial '
        'use and may be delayed. Verify with your broker before acting.',
    'assetQuoteDelayed': 'Delayed',
    'assetQuoteUnavailable': 'No quote',
    'assetSectionMetals': 'Precious metals',
    'assetSectionIndices': 'Indices',
    'assetSectionStocks': 'Stocks',
    'assetPerGram': 'per gram',
    'assetPerOunce': 'per troy ounce',
    'assetRefresh': 'Refresh asset quotes',
    'aboutDeveloper': 'About and developer',
    'developedBy': 'Developed by',
    'versionLabelShort': 'Version',
    'buildLabel': 'Build',
    'website': 'Website',
    'repository': 'Source repository',
    'dataSources': 'Data sources',
    'privacy': 'Privacy',
    'privacyBody':
        'No accounts, analytics, or tracking. Preferences, favorites, quick '
        'conversions, and history stay on this device.',
    'viewRepository': 'Open the repository',
    'marketDataByYahoo': 'Asset data by Yahoo Finance',
    'brandAssets': 'Brand and icons',
    'searchTry': 'Try a different spelling, ISO code, symbol, or alias.',
  },
  AppLanguage.tr: {
    'appTagline': 'Dünyayı tek bir sonuçta toplayın.',
    'appDescription':
        'Sakin, hesaplama odaklı bir çoklu varlık uygulaması. Fiat, kripto, '
        'hisse, metal ve endeksler tek bir USD referansı üzerinden toplanır.',
    'navCalculator': 'Hesap',
    'navMarkets': 'Piyasalar',
    'navFavorites': 'Favoriler',
    'navHistory': 'Geçmiş',
    'navSettings': 'Ayarlar',
    'close': 'Kapat',
    'cancel': 'Vazgeç',
    'retry': 'Yeniden dene',
    'refresh': 'Yenile',
    'refreshAll': 'Tüm verileri yenile',
    'updating': 'Güncelleniyor',
    'live': 'Canlı',
    'cached': 'Önbellek',
    'unavailable': 'Kullanılamıyor',
    'updated': 'Güncellendi',
    'unknown': 'Bilinmiyor',
    'loading': 'Yükleniyor…',
    'clearSearch': 'Aramayı temizle',
    'save': 'Kaydet',
    'delete': 'Sil',
    'remove': 'Kaldır',
    'done': 'Tamam',
    'back': 'Geri',
    'add': 'Ekle',
    'viewDetails': 'Ayrıntıları gör',
    'data': 'Veri',
    'rate': 'Kur',
    'price': 'Fiyat',
    'fiat': 'Fiat',
    'crypto': 'Kripto',
    'fiatCurrencies': 'Fiat para birimleri',
    'cryptoAssets': 'Kripto varlıklar',
    'searchCurrenciesHint': 'Para birimi ve kripto ara',
    'searchByHint': 'Kod, ad, simge veya takma adla arayın.',
    'searchAssetsHint': 'Varlık ara',
    'searchFiatHint': 'Fiat para birimi ara',
    'noCurrencyMatches': '“{query}” ile eşleşen para birimi yok.',
    'addToFavorites': 'Favorilere ekle',
    'removeFromFavorites': 'Favorilerden çıkar',
    'onlyFavorites': 'Sadece favoriler',
    'removeRow': 'Satırı kaldır',
    'addRow': 'Satır ekle',
    'clearRows': 'Satırları temizle',
    'clearRowsTitle': 'Tüm satırlar temizlensin mi?',
    'clearRowsBody':
        'Hesaplama satırlarındaki tutarlar silinir. Geçmiş etkilenmez.',
    'calculatorTitle': 'Hesap',
    'calculatorSubtitle': 'Her satır USD üzerinden çevrilir, sonra tek bir çıktı para biriminde toplanır.',
    'currenciesLabel': 'Para birimleri',
    'amountHint': 'Tutar',
    'currency': 'Para birimi',
    'outputCurrency': 'Çıktı para birimi',
    'outputLabel': 'Çıktı',
    'inputsLabel': 'Girdiler',
    'selectCurrency': 'Para birimi seçin',
    'selectOutputCurrency': 'Çıktı para birimini seçin',
    'result': 'Sonuç',
    'resultEmpty': 'Başlamak için bir tutar girin.',
    'resultInvalid': 'İşaretli satırı düzeltin.',
    'conversionNote': 'Tüm satırlar önce USD’ye çevrilir. Ham para birimleri asla doğrudan toplanmaz.',
    'usdReferenceNote': 'USD, her kur için tek referanstır.',
    'saveToHistory': 'Geçmişe kaydet',
    'calculationSaved': 'Hesaplama geçmişe kaydedildi.',
    'calculationSaveFailed': 'Hesaplama geçmişe kaydedilemedi.',
    'nothingToSave': 'Kaydetmek için geçerli bir tutar girin.',
    'invalidAmount': 'Geçerli bir sayı girin.',
    'amountTooLarge': 'Tutar çok büyük.',
    'resultTooLarge': 'Sonuç hesaplanamayacak kadar büyük.',
    'errorNoRate': '{code} için kur yok.',
    'rowEquivalent': '≈ {amount} {code} karşılığı',
    'rowOne': 'satır',
    'rowMany': 'satır',
    'currencyOne': 'para birimi',
    'currencyMany': 'para birimi',
    'singleCurrency': 'Tek para birimi',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Kurlar',
    'fiatRates': 'Fiat kurları',
    'cryptoPrices': 'Kripto fiyatları',
    'marketData': 'Piyasa verisi',
    'exchangeRates': 'Döviz kurları',
    'ratesAndData': 'Kurlar ve veri',
    'refreshing': 'Yenileniyor…',
    'snapshotSaved':
        'Son anlık görüntü: {time}. Çevrimdışı kullanım için önbelleğe alınır.',
    'noRateSnapshot': 'Henüz kur anlık görüntüsü yok.',
    'rateSnapshot': 'Kur anlık görüntüsü',
    'ratesUnavailable': 'Kurlar kullanılamıyor. Eksik kurlar tahmin edilmez.',
    'ratesUpdateError': 'Kurlar güncellenemedi. Mevcut veriler korundu.',
    'cachedRatesLoadError': 'Önbellek kurları yüklenemedi.',
    'preferencesLoadError': 'Yerel tercihler yüklenemedi.',
    'preferencesSaveError': 'Tercihler bu cihaza kaydedilemedi.',
    'favoritesLoadError': 'Favoriler yüklenemedi.',
    'favoritesSaveError': 'Favoriler bu cihaza kaydedilemedi.',
    'historyLoadError': 'Hesaplama geçmişi yüklenemedi.',
    'historySaveError': 'Hesaplama geçmişi bu cihaza kaydedilemedi.',
    'linkOpenFailed': 'Bağlantı açılamadı.',
    'favoritesTitle': 'Favoriler',
    'favoritesSubtitle':
        'Sık kullandığınız fiat ve kripto varlıklar, güncel kur ve fiyatlarla.',
    'favoriteCurrencies': 'Favori varlıklar',
    'noFavoritesTitle': 'Henüz favori yok.',
    'noFavoritesBody':
        'Piyasalarda veya para birimi seçicideki yıldıza dokunun.',
    'noFavoriteCurrencies':
        'Para birimi seçicideki yıldıza dokunarak favori ekleyin.',
    'browseMarkets': 'Piyasalara göz at',
    'addToCalculator': 'Hesaba ekle',
    'addedCurrencyToCalculator': '{code} hesaba bir satır olarak eklendi.',
    'outputCurrencyChanged': 'Çıktı para birimi {code} olarak ayarlandı.',
    'setAsOutput': 'Çıktı para birimi yap',
    'noMarketQuote': 'Piyasa fiyatı yok',
    'noRate': 'Kur yok',
    'favoriteOne': 'favori',
    'favoriteMany': 'favori',
    'favoritePricesNote':
        'Kripto değişimleri 24 saattir; fiat satırlarında değişim gösterilmez.',
    'historyTitle': 'Geçmiş',
    'historySubtitle': 'Kaydedilen hesaplamalar ve kaydedildikleri andaki kur anlık görüntüsü.',
    'historyEmptyTitle': 'Kaydedilmiş hesap yok.',
    'historyEmptyBody': 'Hesap ekranındaki sonucu geçmişe kaydedin; burada yeniden açabilirsiniz.',
    'goToCalculator': 'Hesaba git',
    'clearHistory': 'Geçmişi temizle',
    'clearHistoryTitle': 'Tüm geçmiş silinsin mi?',
    'clearHistoryBodyOne':
        '1 kayıt bu cihazdan kalıcı olarak silinecek. Bu işlem geri alınamaz.',
    'clearHistoryBodyMany': '{count} kayıt bu cihazdan kalıcı olarak silinecek. Bu işlem geri alınamaz.',
    'clearHistoryConfirm': 'Tümünü sil',
    'historyCleared': 'Geçmiş temizlendi.',
    'historyOne': 'kayıt',
    'historyMany': 'kayıt',
    'storedResult': 'Kaydedilen sonuç',
    'currentResult': 'Güncel sonuç',
    'storedResultNote': '{time} tarihinde kaydedilen kurlarla hesaplandı.',
    'currentResultNote': 'Şu anda kullanılabilir kurlarla yeniden hesaplandı.',
    'restoreToCalculator': 'Hesaba geri yükle',
    'restoredToCalculator': 'Hesap geri yüklendi.',
    'deleteEntry': 'Kaydı sil',
    'entryDeleted': 'Kayıt silindi.',
    'savedWithLiveRates': 'Canlı kurlarla kaydedildi',
    'savedWithCachedRates': 'Önbellek kurlarıyla kaydedildi',
    'savedWithUnavailableRates': 'Kur anlık görüntüsü yok',
    'calculationDetails': 'Hesaplama ayrıntısı',
    'currentRatesUnavailable': 'Güncel kurlarla yeniden hesaplanamıyor.',
    'historyRateSnapshotNote': 'Kaydedilen sonuç değişmez; güncel sonuç canlı kurlara göre hesaplanır.',
    'marketsTitle': 'Piyasalar',
    'marketsSubtitle': 'Kripto, fiat, metal, hisse ve endeksler; kaynakları açıkça belirtilir.',
    'cryptoMarkets': 'Kripto',
    'fiatMarkets': 'Fiat',
    'assetsTab': 'Hisse ve metal',
    'assetsLoaded': '{count} {word} yüklendi',
    'assetOne': 'varlık',
    'assetMany': 'varlık',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Filtre',
    'filterAll': 'Tümü',
    'filterTop100': 'İlk 100',
    'filterPopular': 'Popüler',
    'filterGainers': 'Yükselenler',
    'filterLosers': 'Düşenler',
    'filterFavorites': 'Sadece favoriler',
    'sortBy': 'Sırala',
    'sortMarketCap': 'Piyasa değeri',
    'sortPrice': 'Fiyat',
    'sortChange': '24s değişim',
    'sortName': 'Ad',
    'sortRate': 'Kur',
    'ascending': 'Artan',
    'descending': 'Azalan',
    'loadMore': 'Daha fazla yükle',
    'loadingMore': 'Daha fazla yükleniyor…',
    'marketUnavailableTitle': 'Piyasa verisi kullanılamıyor.',
    'marketUnavailableBody':
        'Bağlantı kurulamadı ve önbellek yok. Fiyatlar asla uydurulmaz.',
    'marketEmpty': 'Sağlayıcı kullanılabilir piyasa fiyatı döndürmedi.',
    'marketRefreshError':
        'Piyasa yenilemesi başarısız oldu. Mevcut fiyatlar korunuyor.',
    'marketCachedNote': '{time} tarihli önbellek fiyatları gösteriliyor.',
    'marketPricesInOutput': 'Fiyatlar seçili çıktı para biriminde gösterilir.',
    'marketPricesInUsd': 'Çıktı kuru yok; fiyatlar USD gösteriliyor.',
    'marketDataDisclaimer': 'Piyasa verileri gösterge niteliğindedir ve yatırım tavsiyesi değildir.',
    'marketsDataBy': 'Veri: CoinGecko',
    'noMarketMatches': 'Eşleşen varlık yok.',
    'noFavoriteAssets':
        'Henüz favori kripto varlığı yok. Bir varlığı yıldızlayın.',
    'searchLoadedOnly': 'Arama, yüklenen {count} varlık içinde yapılır. Kalanlar için daha fazla yükleyin.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Filtreye uyan sonuç yok.',
    'marketCap': 'Piyasa değeri',
    'volume24h': '24s hacim',
    'change24h': '24s',
    'high': 'Yüksek',
    'low': 'Düşük',
    'periodChange': 'Dönem değişimi',
    'chartTitle': '{name} fiyat grafiği',
    'chartLoading': 'Grafik yükleniyor…',
    'chartUnavailable': 'Bu aralık için grafik verisi kullanılamıyor.',
    'chartCachedNote': 'Önbellek grafiği gösteriliyor.',
    'chartError': 'Grafik güncellenemedi.',
    'chartRetry': 'Grafiği yeniden dene',
    'chartRange': 'Aralık',
    'chart24h': '24s',
    'chart7d': '7g',
    'chart30d': '30g',
    'chartUsdNote': 'Grafik fiyatları CoinGecko’dan USD olarak gösterilir.',
    'viewChart': 'Grafiği gör',
    'referenceCurrency': 'Referans para birimi',
    'selectReference': 'Referans para birimi seçin',
    'fiatReferenceNote': 'Değerler 1 {reference} karşılığı olarak gösterilir.',
    'fiatRateListNote':
        'Fiat kurları günlük sağlayıcı verisidir; 24s değişim gösterilmez.',
    'noFiatRates': 'Seçili referans için fiat kuru yok.',
    'fiatMarketStatus': 'Fiat kur sağlayıcısı: ExchangeRate-API',
    'selectOutputOrRow': 'Hesaba satır olarak ekle veya çıktı para birimi yap.',
    'settingsTitle': 'Ayarlar',
    'settingsSubtitle': 'Görünüm, dil, kurlar, veri ve kaynak bilgileri.',
    'preferencesTitle': 'Tercihler',
    'appearance': 'Görünüm',
    'appearanceDescription':
        'Koyu tema varsayılandır. Açık tema aynı sakin paleti kullanır.',
    'themeDark': 'Koyu',
    'themeLight': 'Açık',
    'themeSystem': 'Sistem',
    'language': 'Dil',
    'languageDescription':
        'Arayüz sekiz dilde sunulur. Para birimi araması yerelleşmiş adları, '
        'ISO kodlarını, simgeleri ve takma adları da anlar.',
    'settingsOutputDescription': 'Her toplam bu para biriminde ifade edilir. Kur mevcut olduğunda piyasa fiyatları da bu para birimini izler.',
    'settingsRatesDescription': 'Canlı ve önbellek anlık görüntüleri ayrı etiketlenir. Yenileme fiat, kripto ve piyasa sayfalarını birlikte günceller.',
    'marketOverview': 'Piyasa görünümü',
    'storage': 'Depolama',
    'storageDescription': 'Tercihler, favoriler, hızlı çevrimler ve geçmiş bu cihazda saklanır. Kur ve piyasa anlık görüntüleri çevrimdışı kullanım için önbelleğe alınır.',
    'favoritesSavedOne': 'favori kayıtlı',
    'favoritesSavedMany': 'favori kayıtlı',
    'historySavedOne': 'hesap kayıtlı',
    'historySavedMany': 'hesap kayıtlı',
    'attribution': 'Kaynak bilgisi',
    'fiatDataBy': 'Fiat verisi:',
    'cryptoDataBy': 'kripto verisi:',
    'dataDescription': 'Kurlar gösterge niteliğindedir ve yatırım tavsiyesi değildir. Kaynak sağlayıcılar bağımsızdır; Birimm onlara bağlı değildir.',
    'about': 'Birimm hakkında',
    'aboutBody': 'Birimm, çoklu varlık hesaplamasını tek bir net sonuca indirgeyen sakin bir araçtır. Fiat, kripto, hisse, metal ve endeksler aynı USD referansı üzerinden çevrilir; eksik kurlar tahmin edilmez.',
    'closeSettings': 'Ayarları kapat',
    'quickTitle': 'Hızlı çevrim',
    'quickSubtitle': 'Tek tutar, iki varlık, anında sonuç. Gelişmiş satır hesaplayıcı bir dokunuş uzakta.',
    'quickTab': 'Hızlı',
    'advancedTab': 'Gelişmiş',
    'quickCardTitle': 'Çevir',
    'quickAmountLabel': 'Tutar',
    'quickFrom': 'Kaynak',
    'quickTo': 'Hedef',
    'quickSwap': 'Para birimlerini değiştir',
    'quickResultLabel': 'Çevrilen tutar',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Çevrim yaz',
    'quickParseHint': 'örn. 100 USD to EUR',
    'quickParseExamples':
        '“5 manat kaç TL” veya “10 gram altın kaç AZN” deneyin.',
    'quickParseInvalid': 'Bu çevrim okunamadı. Bir tutar ve iki varlık girin, örneğin “100 USD to EUR”.',
    'quickParseAmbiguous': '“{tokens}” birden fazla varlıkla eşleşiyor. Seçicilerden birini seçin.',
    'quickRecent': 'Son çevrimler',
    'quickNoRecent': 'Son çevrimleriniz burada görünecek.',
    'quickClearRecent': 'Son çevrimleri temizle',
    'quickUseInCalculator': 'Gelişmiş hesaba aktar',
    'quickGold': 'Altın',
    'quickSilver': 'Gümüş',
    'quickMetals': 'Metaller',
    'quickGram': 'gram',
    'quickPerGram': 'gram başına',
    'quickNoRate': 'Bu çevrim için kur eksik. Tahmini bir değer gösterilmez.',
    'quickSelectPrompt': 'Kaynak ve hedef varlığı seçin.',
    'quickEquivalent': 'USD referansı üzerinden çevrildi.',
    'quickFavorites': 'Favoriler',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 gram altın → AZN',
    'quickAddedToCalculator': 'Çevrim gelişmiş hesaplayıcıya eklendi.',
    'copy': 'Kopyala',
    'copyDone': 'Kopyalandı.',
    'assetsTitle': 'Hisse ve metaller',
    'assetsSubtitle':
        'Önemli uluslararası hisseler, BIST şirketleri, metaller ve endeksler.',
    'assetSearchHint': 'Ad, sembol, borsa veya endeks ara',
    'assetDelayNote':
        'Fiyatlar gecikmeli olabilir. Her fiyatla zaman damgası gösterilir; '
        'hiçbir değer tahmin edilmez.',
    'assetSourceBy': 'Fiyatlar: Yahoo Finance',
    'assetUnavailableTitle': 'Varlık fiyatları kullanılamıyor.',
    'assetUnavailableBody':
        'Fiyat sağlayıcısına ulaşılamadı ve önbellek yok. Yer tutucu fiyat '
        'gösterilmez.',
    'assetCachedNote': '{time} tarihli önbellek varlık fiyatları gösteriliyor.',
    'assetRefreshError':
        'Varlık fiyatları yenilenemedi. Mevcut fiyatlar korundu.',
    'assetPrice': 'Fiyat',
    'assetChange': 'Değişim',
    'assetPreviousClose': 'Önceki kapanış',
    'assetMarketTime': 'Fiyat zamanı',
    'assetExchange': 'Borsa',
    'assetCurrency': 'Fiyat para birimi',
    'assetUseInQuick': 'Hızlı çevrimde kullan',
    'assetNoMatches': 'Bu aramayla eşleşen varlık yok.',
    'assetDataProviderNote':
        'Varlık verileri kişisel, ticari olmayan kullanım için Yahoo Finance '
        'tarafından sağlanır ve gecikmeli olabilir. İşlem öncesi aracı '
        'kurumunuzdan doğrulayın.',
    'assetQuoteDelayed': 'Gecikmeli',
    'assetQuoteUnavailable': 'Fiyat yok',
    'assetSectionMetals': 'Değerli metaller',
    'assetSectionIndices': 'Endeksler',
    'assetSectionStocks': 'Hisseler',
    'assetPerGram': 'gram başına',
    'assetPerOunce': 'troy ons başına',
    'assetRefresh': 'Varlık fiyatlarını yenile',
    'aboutDeveloper': 'Hakkında ve geliştirici',
    'developedBy': 'Geliştiren',
    'versionLabelShort': 'Sürüm',
    'buildLabel': 'Derleme',
    'website': 'Web sitesi',
    'repository': 'Kaynak deposu',
    'dataSources': 'Veri kaynakları',
    'privacy': 'Gizlilik',
    'privacyBody':
        'Hesap, analitik veya izleme yok. Tercihler, favoriler, hızlı çevrimler '
        've geçmiş bu cihazda kalır.',
    'viewRepository': 'Depoyu aç',
    'marketDataByYahoo': 'Varlık verisi: Yahoo Finance',
    'brandAssets': 'Marka ve simgeler',
    'searchTry': 'Farklı bir yazım, ISO kodu, simge veya takma ad deneyin.',
  },
  AppLanguage.ru: {
    'appTagline': 'Соберите весь мир в одной ясной сумме.',
    'appDescription':
        'Спокойное приложение для расчётов с несколькими валютами. Фиат, '
        'криптовалюты, акции, металлы и индексы складываются через единый '
        'ориентир USD.',
    'navCalculator': 'Расчёт',
    'navMarkets': 'Рынки',
    'navFavorites': 'Избранное',
    'navHistory': 'История',
    'navSettings': 'Настройки',
    'close': 'Закрыть',
    'cancel': 'Отмена',
    'retry': 'Повторить',
    'refresh': 'Обновить',
    'refreshAll': 'Обновить все данные',
    'updating': 'Обновление',
    'live': 'Онлайн',
    'cached': 'Кэш',
    'unavailable': 'Недоступно',
    'updated': 'Обновлено',
    'unknown': 'Неизвестно',
    'loading': 'Загрузка…',
    'clearSearch': 'Очистить поиск',
    'save': 'Сохранить',
    'delete': 'Удалить',
    'remove': 'Убрать',
    'done': 'Готово',
    'back': 'Назад',
    'add': 'Добавить',
    'viewDetails': 'Подробнее',
    'data': 'Данные',
    'rate': 'Курс',
    'price': 'Цена',
    'fiat': 'Фиат',
    'crypto': 'Крипто',
    'fiatCurrencies': 'Фиатные валюты',
    'cryptoAssets': 'Криптоактивы',
    'searchCurrenciesHint': 'Поиск валют и крипто',
    'searchByHint': 'Ищите по коду, названию, символу или псевдониму.',
    'searchAssetsHint': 'Поиск активов',
    'searchFiatHint': 'Поиск фиатных валют',
    'noCurrencyMatches': 'По запросу «{query}» ничего не найдено.',
    'addToFavorites': 'В избранное',
    'removeFromFavorites': 'Убрать из избранного',
    'onlyFavorites': 'Только избранное',
    'removeRow': 'Удалить строку',
    'addRow': 'Добавить строку',
    'clearRows': 'Очистить строки',
    'clearRowsTitle': 'Очистить все строки?',
    'clearRowsBody': 'Суммы в расчёте будут очищены. История не затронута.',
    'calculatorTitle': 'Расчёт',
    'calculatorSubtitle':
        'Каждая строка пересчитывается через USD, затем складывается в одной '
        'валюте результата.',
    'currenciesLabel': 'Валюты',
    'amountHint': 'Сумма',
    'currency': 'Валюта',
    'outputCurrency': 'Валюта результата',
    'outputLabel': 'Итог',
    'inputsLabel': 'Строки',
    'selectCurrency': 'Выберите валюту',
    'selectOutputCurrency': 'Выберите валюту результата',
    'result': 'Результат',
    'resultEmpty': 'Введите сумму, чтобы начать.',
    'resultInvalid': 'Исправьте выделенную строку.',
    'conversionNote':
        'Все строки сначала переводятся в USD. Сырые валюты никогда не '
        'складываются напрямую.',
    'usdReferenceNote': 'USD — единый ориентир для каждого курса.',
    'saveToHistory': 'Сохранить в историю',
    'calculationSaved': 'Расчёт сохранён в историю.',
    'calculationSaveFailed': 'Не удалось сохранить расчёт в историю.',
    'nothingToSave': 'Введите корректную сумму перед сохранением.',
    'invalidAmount': 'Введите корректное число.',
    'amountTooLarge': 'Сумма слишком велика.',
    'resultTooLarge': 'Результат слишком велик для расчёта.',
    'errorNoRate': 'Для {code} нет курса.',
    'rowEquivalent': '≈ {amount} {code} эквивалент',
    'rowOne': 'строка',
    'rowMany': 'строк',
    'currencyOne': 'валюта',
    'currencyMany': 'валют',
    'singleCurrency': 'Одна валюта',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Курсы',
    'fiatRates': 'Курсы фиата',
    'cryptoPrices': 'Цены крипто',
    'marketData': 'Рыночные данные',
    'exchangeRates': 'Обменные курсы',
    'ratesAndData': 'Курсы и данные',
    'refreshing': 'Обновление…',
    'snapshotSaved': 'Последний снимок: {time}. Кэшируется для офлайн-доступа.',
    'noRateSnapshot': 'Снимка курсов пока нет.',
    'rateSnapshot': 'Снимок курсов',
    'ratesUnavailable': 'Курсы недоступны. Отсутствующие курсы не оцениваются.',
    'ratesUpdateError': 'Не удалось обновить курсы. Данные сохранены.',
    'cachedRatesLoadError': 'Не удалось загрузить кэш курсов.',
    'preferencesLoadError': 'Не удалось загрузить локальные настройки.',
    'preferencesSaveError': 'Не удалось сохранить настройки на устройстве.',
    'favoritesLoadError': 'Не удалось загрузить избранное.',
    'favoritesSaveError': 'Не удалось сохранить избранное на устройстве.',
    'historyLoadError': 'Не удалось загрузить историю расчётов.',
    'historySaveError': 'Не удалось сохранить историю на устройстве.',
    'linkOpenFailed': 'Не удалось открыть ссылку.',
    'favoritesTitle': 'Избранное',
    'favoritesSubtitle':
        'Ваши основные фиатные и криптоактивы с актуальными курсами и ценами.',
    'favoriteCurrencies': 'Избранные активы',
    'noFavoritesTitle': 'Избранного пока нет.',
    'noFavoritesBody':
        'Отметьте актив звездой на странице «Рынки» или в выборе валюты.',
    'noFavoriteCurrencies':
        'Отметьте валюту звездой в списке, чтобы сохранить её здесь.',
    'browseMarkets': 'Открыть рынки',
    'addToCalculator': 'Добавить в расчёт',
    'addedCurrencyToCalculator': '{code} добавлена строкой в расчёт.',
    'outputCurrencyChanged': 'Валюта результата: {code}.',
    'setAsOutput': 'Сделать валютой результата',
    'noMarketQuote': 'Нет рыночной цены',
    'noRate': 'Нет курса',
    'favoriteOne': 'избранный',
    'favoriteMany': 'избранных',
    'favoritePricesNote':
        'Изменение крипто — за 24 ч; для фиата изменение не показывается.',
    'historyTitle': 'История',
    'historySubtitle':
        'Сохранённые расчёты и снимок курсов, который они использовали.',
    'historyEmptyTitle': 'Сохранённых расчётов пока нет.',
    'historyEmptyBody': 'Сохраните результат в расчёте и откройте его здесь.',
    'goToCalculator': 'Перейти к расчёту',
    'clearHistory': 'Очистить историю',
    'clearHistoryTitle': 'Удалить всю историю?',
    'clearHistoryBodyOne':
        '1 сохранённый расчёт будет безвозвратно удалён с этого устройства. '
        'Отменить это нельзя.',
    'clearHistoryBodyMany':
        'Сохранённые расчёты ({count}) будут безвозвратно удалены с этого '
        'устройства. Отменить это нельзя.',
    'clearHistoryConfirm': 'Удалить всё',
    'historyCleared': 'История очищена.',
    'historyOne': 'расчёт',
    'historyMany': 'расчётов',
    'storedResult': 'Сохранённый результат',
    'currentResult': 'Текущий результат',
    'storedResultNote': 'Рассчитано по курсам, сохранённым {time}.',
    'currentResultNote': 'Пересчитано по доступным сейчас курсам.',
    'restoreToCalculator': 'Вернуть в расчёт',
    'restoredToCalculator': 'Расчёт восстановлен.',
    'deleteEntry': 'Удалить запись',
    'entryDeleted': 'Запись удалена.',
    'savedWithLiveRates': 'Сохранено с онлайн-курсами',
    'savedWithCachedRates': 'Сохранено с курсами из кэша',
    'savedWithUnavailableRates': 'Без снимка курсов',
    'calculationDetails': 'Детали расчёта',
    'currentRatesUnavailable': 'Невозможно пересчитать по текущим курсам.',
    'historyRateSnapshotNote': 'Сохранённый результат не меняется; текущий считается по актуальным курсам.',
    'marketsTitle': 'Рынки',
    'marketsSubtitle':
        'Крипто, фиат, металлы, акции и индексы с указанием источников.',
    'cryptoMarkets': 'Крипто',
    'fiatMarkets': 'Фиат',
    'assetsTab': 'Акции и металлы',
    'assetsLoaded': 'Загружено: {count} {word}',
    'assetOne': 'актив',
    'assetMany': 'активов',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Фильтр',
    'filterAll': 'Все',
    'filterTop100': 'Топ-100',
    'filterPopular': 'Популярные',
    'filterGainers': 'Растущие',
    'filterLosers': 'Падающие',
    'filterFavorites': 'Только избранное',
    'sortBy': 'Сортировка',
    'sortMarketCap': 'Капитализация',
    'sortPrice': 'Цена',
    'sortChange': 'Изменение за 24 ч',
    'sortName': 'Название',
    'sortRate': 'Курс',
    'ascending': 'По возрастанию',
    'descending': 'По убыванию',
    'loadMore': 'Загрузить ещё',
    'loadingMore': 'Загрузка…',
    'marketUnavailableTitle': 'Рыночные данные недоступны.',
    'marketUnavailableBody':
        'Нет связи и нет кэша. Цены никогда не выдумываются.',
    'marketEmpty': 'Провайдер не вернул пригодных рыночных цен.',
    'marketRefreshError': 'Не удалось обновить рынок. Текущие цены сохранены.',
    'marketCachedNote': 'Показаны цены из кэша от {time}.',
    'marketPricesInOutput': 'Цены показаны в выбранной валюте результата.',
    'marketPricesInUsd': 'Курс результата недоступен; цены показаны в USD.',
    'marketDataDisclaimer':
        'Рыночные данные носят справочный характер и не являются '
        'инвестиционной рекомендацией.',
    'marketsDataBy': 'Данные: CoinGecko',
    'noMarketMatches': 'Нет активов по этим фильтрам.',
    'noFavoriteAssets':
        'Избранных криптоактивов пока нет. Отметьте актив звездой.',
    'searchLoadedOnly': 'Поиск идёт по {count} загруженным активам. Загрузите ещё, чтобы увидеть остальные.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Ничего не соответствует фильтру.',
    'marketCap': 'Капитализация',
    'volume24h': 'Объём за 24 ч',
    'change24h': '24 ч',
    'high': 'Максимум',
    'low': 'Минимум',
    'periodChange': 'Изменение за период',
    'chartTitle': 'График цены {name}',
    'chartLoading': 'Загрузка графика…',
    'chartUnavailable': 'Данные графика для этого диапазона недоступны.',
    'chartCachedNote': 'Показан график из кэша.',
    'chartError': 'Не удалось обновить график.',
    'chartRetry': 'Повторить график',
    'chartRange': 'Диапазон',
    'chart24h': '24 ч',
    'chart7d': '7 дн',
    'chart30d': '30 дн',
    'chartUsdNote': 'Цены графика показаны в USD от CoinGecko.',
    'viewChart': 'Открыть график',
    'referenceCurrency': 'Валюта отсчёта',
    'selectReference': 'Выберите валюту отсчёта',
    'fiatReferenceNote': 'Значения показаны как сумма за 1 {reference}.',
    'fiatRateListNote': 'Курсы фиата — ежедневные данные провайдера; изменение за 24 ч не показывается.',
    'noFiatRates': 'Для этой валюты отсчёта нет курсов фиата.',
    'fiatMarketStatus': 'Курсы фиата: ExchangeRate-API',
    'selectOutputOrRow':
        'Добавьте строкой в расчёт или сделайте валютой результата.',
    'settingsTitle': 'Настройки',
    'settingsSubtitle': 'Вид, язык, курсы, данные и источники.',
    'preferencesTitle': 'Параметры',
    'appearance': 'Оформление',
    'appearanceDescription':
        'Тёмная тема по умолчанию. Светлая сохраняет ту же спокойную палитру.',
    'themeDark': 'Тёмная',
    'themeLight': 'Светлая',
    'themeSystem': 'Системная',
    'language': 'Язык',
    'languageDescription':
        'Интерфейс доступен на восьми языках. Поиск валют понимает локальные '
        'названия, коды ISO, символы и псевдонимы.',
    'settingsOutputDescription':
        'Каждая сумма выражается в этой валюте. Рыночные цены следуют за ней '
        'при наличии курса.',
    'settingsRatesDescription':
        'Онлайн- и кэшированные снимки помечаются отдельно. Обновление меняет '
        'фиат, крипто и рыночные страницы вместе.',
    'marketOverview': 'Обзор рынка',
    'storage': 'Хранилище',
    'storageDescription':
        'Настройки, избранное, быстрые конверсии и история остаются на этом '
        'устройстве. Снимки курсов и рынка кэшируются для офлайн-доступа.',
    'favoritesSavedOne': 'избранный актив сохранён',
    'favoritesSavedMany': 'избранных активов сохранено',
    'historySavedOne': 'расчёт сохранён',
    'historySavedMany': 'расчётов сохранено',
    'attribution': 'Источники',
    'fiatDataBy': 'Данные фиата:',
    'cryptoDataBy': 'данные крипто:',
    'dataDescription':
        'Курсы носят справочный характер и не являются инвестиционной '
        'рекомендацией. Провайдеры независимы; Birimm с ними не связан.',
    'about': 'О Birimm',
    'aboutBody':
        'Birimm — спокойный инструмент, сводящий расчёты с разными активами к '
        'одной ясной сумме. Фиат, крипто, акции, металлы и индексы '
        'пересчитываются через единый ориентир USD; отсутствующие курсы не '
        'выдумываются.',
    'closeSettings': 'Закрыть настройки',
    'quickTitle': 'Быстрая конверсия',
    'quickSubtitle':
        'Одна сумма, два актива, мгновенный ответ. Полный калькулятор строк — '
        'в одном нажатии.',
    'quickTab': 'Быстро',
    'advancedTab': 'Расширенно',
    'quickCardTitle': 'Конвертировать',
    'quickAmountLabel': 'Сумма',
    'quickFrom': 'Из',
    'quickTo': 'В',
    'quickSwap': 'Поменять валюты',
    'quickResultLabel': 'Результат',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Введите конверсию',
    'quickParseHint': 'например, 100 USD to EUR',
    'quickParseExamples':
        'Попробуйте «5 манат в лиры» или «10 грамм золота в AZN».',
    'quickParseInvalid':
        'Не удалось разобрать запрос. Укажите сумму и два актива, например '
        '«100 USD to EUR».',
    'quickParseAmbiguous':
        '«{tokens}» совпадает с несколькими активами. Выберите в списках.',
    'quickRecent': 'Недавние конверсии',
    'quickNoRecent': 'Здесь появятся ваши недавние конверсии.',
    'quickClearRecent': 'Очистить недавние конверсии',
    'quickUseInCalculator': 'В расширенный калькулятор',
    'quickGold': 'Золото',
    'quickSilver': 'Серебро',
    'quickMetals': 'Металлы',
    'quickGram': 'грамм',
    'quickPerGram': 'за грамм',
    'quickNoRate':
        'Для этой конверсии не хватает курса. Оценка не показывается.',
    'quickSelectPrompt': 'Выберите исходный и целевой активы.',
    'quickEquivalent': 'Пересчитано через ориентир USD.',
    'quickFavorites': 'Избранное',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 г золота → AZN',
    'quickAddedToCalculator': 'Конверсия добавлена в расширенный калькулятор.',
    'copy': 'Копировать',
    'copyDone': 'Скопировано.',
    'assetsTitle': 'Акции и металлы',
    'assetsSubtitle':
        'Крупные международные акции, компании BIST, металлы и индексы.',
    'assetSearchHint': 'Поиск по названию, тикеру, бирже или индексу',
    'assetDelayNote':
        'Котировки могут быть с задержкой. Время указано рядом с каждой ценой; '
        'значения не оцениваются.',
    'assetSourceBy': 'Котировки: Yahoo Finance',
    'assetUnavailableTitle': 'Котировки активов недоступны.',
    'assetUnavailableBody':
        'Не удалось связаться с провайдером и нет кэша. Фиктивные цены не '
        'показываются.',
    'assetCachedNote': 'Показаны котировки из кэша от {time}.',
    'assetRefreshError': 'Не удалось обновить котировки. Прежние сохранены.',
    'assetPrice': 'Цена',
    'assetChange': 'Изменение',
    'assetPreviousClose': 'Предыдущее закрытие',
    'assetMarketTime': 'Время котировки',
    'assetExchange': 'Биржа',
    'assetCurrency': 'Валюта котировки',
    'assetUseInQuick': 'Конвертировать быстро',
    'assetNoMatches': 'Нет активов по этому запросу.',
    'assetDataProviderNote':
        'Данные активов предоставляет Yahoo Finance для личного '
        'некоммерческого использования; возможна задержка. Проверяйте у '
        'своего брокера перед сделкой.',
    'assetQuoteDelayed': 'С задержкой',
    'assetQuoteUnavailable': 'Нет котировки',
    'assetSectionMetals': 'Драгоценные металлы',
    'assetSectionIndices': 'Индексы',
    'assetSectionStocks': 'Акции',
    'assetPerGram': 'за грамм',
    'assetPerOunce': 'за тройскую унцию',
    'assetRefresh': 'Обновить котировки',
    'aboutDeveloper': 'О приложении и разработчике',
    'developedBy': 'Разработчик',
    'versionLabelShort': 'Версия',
    'buildLabel': 'Сборка',
    'website': 'Сайт',
    'repository': 'Репозиторий',
    'dataSources': 'Источники данных',
    'privacy': 'Конфиденциальность',
    'privacyBody':
        'Нет аккаунтов, аналитики и отслеживания. Настройки, избранное, быстрые '
        'конверсии и история остаются на устройстве.',
    'viewRepository': 'Открыть репозиторий',
    'marketDataByYahoo': 'Данные активов: Yahoo Finance',
    'brandAssets': 'Бренд и иконки',
    'searchTry': 'Попробуйте другое написание, код ISO, символ или псевдоним.',
  },
  AppLanguage.es: {
    'appTagline': 'Suma el mundo en un total claro.',
    'appDescription':
        'Una app tranquila centrada en el cálculo con varias divisas. Fiat, '
        'cripto, acciones, metales e índices se suman mediante una referencia '
        'única en USD.',
    'navCalculator': 'Calcular',
    'navMarkets': 'Mercados',
    'navFavorites': 'Favoritos',
    'navHistory': 'Historial',
    'navSettings': 'Ajustes',
    'close': 'Cerrar',
    'cancel': 'Cancelar',
    'retry': 'Reintentar',
    'refresh': 'Actualizar',
    'refreshAll': 'Actualizar todos los datos',
    'updating': 'Actualizando',
    'live': 'En vivo',
    'cached': 'En caché',
    'unavailable': 'No disponible',
    'updated': 'Actualizado',
    'unknown': 'Desconocido',
    'loading': 'Cargando…',
    'clearSearch': 'Borrar búsqueda',
    'save': 'Guardar',
    'delete': 'Eliminar',
    'remove': 'Quitar',
    'done': 'Listo',
    'back': 'Atrás',
    'add': 'Añadir',
    'viewDetails': 'Ver detalles',
    'data': 'Datos',
    'rate': 'Tasa',
    'price': 'Precio',
    'fiat': 'Fiat',
    'crypto': 'Cripto',
    'fiatCurrencies': 'Divisas fiat',
    'cryptoAssets': 'Activos cripto',
    'searchCurrenciesHint': 'Buscar divisas y cripto',
    'searchByHint': 'Busca por código, nombre, símbolo o alias.',
    'searchAssetsHint': 'Buscar activos',
    'searchFiatHint': 'Buscar divisas fiat',
    'noCurrencyMatches': 'Ninguna divisa coincide con «{query}».',
    'addToFavorites': 'Añadir a favoritos',
    'removeFromFavorites': 'Quitar de favoritos',
    'onlyFavorites': 'Solo favoritos',
    'removeRow': 'Quitar fila',
    'addRow': 'Añadir fila',
    'clearRows': 'Borrar filas',
    'clearRowsTitle': '¿Borrar todas las filas?',
    'clearRowsBody':
        'Se borran los importes del cálculo. El historial no se modifica.',
    'calculatorTitle': 'Calcular',
    'calculatorSubtitle': 'Cada fila se convierte a USD y luego se suma en una sola divisa de salida.',
    'currenciesLabel': 'Divisas',
    'amountHint': 'Importe',
    'currency': 'Divisa',
    'outputCurrency': 'Divisa de salida',
    'outputLabel': 'Salida',
    'inputsLabel': 'Entradas',
    'selectCurrency': 'Seleccionar divisa',
    'selectOutputCurrency': 'Seleccionar divisa de salida',
    'result': 'Resultado',
    'resultEmpty': 'Introduce un importe para empezar.',
    'resultInvalid': 'Corrige la fila resaltada.',
    'conversionNote':
        'Todas las filas se convierten primero a USD. Nunca se suman divisas '
        'sin convertir.',
    'usdReferenceNote': 'USD es la referencia única de cada tasa.',
    'saveToHistory': 'Guardar en el historial',
    'calculationSaved': 'Cálculo guardado en el historial.',
    'calculationSaveFailed': 'No se pudo guardar el cálculo en el historial.',
    'nothingToSave': 'Introduce un importe válido antes de guardar.',
    'invalidAmount': 'Introduce un número válido.',
    'amountTooLarge': 'El importe es demasiado grande.',
    'resultTooLarge': 'El resultado es demasiado grande para calcularlo.',
    'errorNoRate': 'No hay tasa disponible para {code}.',
    'rowEquivalent': '≈ {amount} {code} equivalente',
    'rowOne': 'fila',
    'rowMany': 'filas',
    'currencyOne': 'divisa',
    'currencyMany': 'divisas',
    'singleCurrency': 'Una sola divisa',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Tasas',
    'fiatRates': 'Tasas fiat',
    'cryptoPrices': 'Precios cripto',
    'marketData': 'Datos de mercado',
    'exchangeRates': 'Tipos de cambio',
    'ratesAndData': 'Tasas y datos',
    'refreshing': 'Actualizando…',
    'snapshotSaved':
        'Última instantánea: {time}. Guardada para uso sin conexión.',
    'noRateSnapshot': 'Aún no hay instantánea de tasas.',
    'rateSnapshot': 'Instantánea de tasas',
    'ratesUnavailable':
        'Las tasas no están disponibles. Las tasas ausentes nunca se estiman.',
    'ratesUpdateError':
        'No se pudieron actualizar las tasas. Se conservaron los datos.',
    'cachedRatesLoadError': 'No se pudieron cargar las tasas en caché.',
    'preferencesLoadError': 'No se pudieron cargar las preferencias locales.',
    'preferencesSaveError': 'No se pudieron guardar las preferencias.',
    'favoritesLoadError': 'No se pudieron cargar los favoritos.',
    'favoritesSaveError': 'No se pudieron guardar los favoritos.',
    'historyLoadError': 'No se pudo cargar el historial.',
    'historySaveError': 'No se pudo guardar el historial.',
    'linkOpenFailed': 'No se pudo abrir el enlace.',
    'favoritesTitle': 'Favoritos',
    'favoritesSubtitle':
        'Tus divisas y cripto habituales, con tasas y precios actuales.',
    'favoriteCurrencies': 'Activos favoritos',
    'noFavoritesTitle': 'Aún no hay favoritos.',
    'noFavoritesBody': 'Marca un activo con la estrella en Mercados o en el selector de divisas.',
    'noFavoriteCurrencies':
        'Marca una divisa en el selector para conservarla aquí.',
    'browseMarkets': 'Explorar mercados',
    'addToCalculator': 'Añadir al cálculo',
    'addedCurrencyToCalculator': '{code} se añadió como fila del cálculo.',
    'outputCurrencyChanged': 'Divisa de salida establecida en {code}.',
    'setAsOutput': 'Usar como salida',
    'noMarketQuote': 'Sin precio de mercado',
    'noRate': 'Sin tasa',
    'favoriteOne': 'favorito',
    'favoriteMany': 'favoritos',
    'favoritePricesNote':
        'La variación cripto es de 24 h; las filas fiat no muestran variación.',
    'historyTitle': 'Historial',
    'historySubtitle':
        'Cálculos guardados y la instantánea de tasas que usaron.',
    'historyEmptyTitle': 'Aún no hay cálculos guardados.',
    'historyEmptyBody': 'Guarda un resultado desde el cálculo y ábrelo aquí.',
    'goToCalculator': 'Ir al cálculo',
    'clearHistory': 'Borrar historial',
    'clearHistoryTitle': '¿Borrar todo el historial?',
    'clearHistoryBodyOne':
        '1 cálculo guardado se eliminará permanentemente de este dispositivo. '
        'No se puede deshacer.',
    'clearHistoryBodyMany':
        'Se eliminarán permanentemente {count} cálculos guardados de este '
        'dispositivo. No se puede deshacer.',
    'clearHistoryConfirm': 'Eliminar todo',
    'historyCleared': 'Historial borrado.',
    'historyOne': 'cálculo',
    'historyMany': 'cálculos',
    'storedResult': 'Resultado guardado',
    'currentResult': 'Resultado actual',
    'storedResultNote': 'Calculado con las tasas guardadas el {time}.',
    'currentResultNote': 'Recalculado con las tasas disponibles ahora.',
    'restoreToCalculator': 'Restaurar en el cálculo',
    'restoredToCalculator': 'Cálculo restaurado.',
    'deleteEntry': 'Eliminar entrada',
    'entryDeleted': 'Entrada eliminada.',
    'savedWithLiveRates': 'Guardado con tasas en vivo',
    'savedWithCachedRates': 'Guardado con tasas en caché',
    'savedWithUnavailableRates': 'Sin instantánea de tasas',
    'calculationDetails': 'Detalles del cálculo',
    'currentRatesUnavailable': 'No se puede recalcular con las tasas actuales.',
    'historyRateSnapshotNote':
        'El resultado guardado no cambia; el actual usa las tasas en vivo.',
    'marketsTitle': 'Mercados',
    'marketsSubtitle':
        'Cripto, fiat, metales, acciones e índices con fuentes explícitas.',
    'cryptoMarkets': 'Cripto',
    'fiatMarkets': 'Fiat',
    'assetsTab': 'Acciones y metales',
    'assetsLoaded': '{count} {word} cargados',
    'assetOne': 'activo',
    'assetMany': 'activos',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Filtro',
    'filterAll': 'Todo',
    'filterTop100': 'Top 100',
    'filterPopular': 'Populares',
    'filterGainers': 'Suben',
    'filterLosers': 'Bajan',
    'filterFavorites': 'Solo favoritos',
    'sortBy': 'Ordenar',
    'sortMarketCap': 'Capitalización',
    'sortPrice': 'Precio',
    'sortChange': 'Variación 24 h',
    'sortName': 'Nombre',
    'sortRate': 'Tasa',
    'ascending': 'Ascendente',
    'descending': 'Descendente',
    'loadMore': 'Cargar más',
    'loadingMore': 'Cargando más…',
    'marketUnavailableTitle': 'Los datos de mercado no están disponibles.',
    'marketUnavailableBody':
        'No se pudo conectar y no hay caché. Los precios nunca se inventan.',
    'marketEmpty': 'El proveedor no devolvió precios de mercado utilizables.',
    'marketRefreshError': 'Falló la actualización del mercado. Se conservan los precios actuales.',
    'marketCachedNote': 'Mostrando precios en caché de {time}.',
    'marketPricesInOutput':
        'Los precios se muestran en la divisa de salida seleccionada.',
    'marketPricesInUsd':
        'La tasa de salida no está disponible; los precios se muestran en USD.',
    'marketDataDisclaimer': 'Los datos de mercado son indicativos y no constituyen asesoramiento financiero.',
    'marketsDataBy': 'Datos de CoinGecko',
    'noMarketMatches': 'Ningún activo coincide con estos filtros.',
    'noFavoriteAssets':
        'Aún no hay criptoactivos favoritos. Marca uno con la estrella.',
    'searchLoadedOnly': 'La búsqueda cubre los {count} activos cargados. Carga más para ver el resto.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Nada coincide con este filtro.',
    'marketCap': 'Capitalización',
    'volume24h': 'Volumen 24 h',
    'change24h': '24 h',
    'high': 'Máximo',
    'low': 'Mínimo',
    'periodChange': 'Variación del periodo',
    'chartTitle': 'Gráfico de precio de {name}',
    'chartLoading': 'Cargando gráfico…',
    'chartUnavailable': 'No hay datos de gráfico para este rango.',
    'chartCachedNote': 'Mostrando un gráfico en caché.',
    'chartError': 'No se pudo actualizar el gráfico.',
    'chartRetry': 'Reintentar gráfico',
    'chartRange': 'Rango',
    'chart24h': '24 h',
    'chart7d': '7 d',
    'chart30d': '30 d',
    'chartUsdNote': 'Los precios del gráfico se muestran en USD de CoinGecko.',
    'viewChart': 'Ver gráfico',
    'referenceCurrency': 'Divisa de referencia',
    'selectReference': 'Seleccionar divisa de referencia',
    'fiatReferenceNote': 'Los valores se muestran por 1 {reference}.',
    'fiatRateListNote': 'Las tasas fiat son datos diarios del proveedor; no se muestra variación de 24 h.',
    'noFiatRates': 'No hay tasas fiat para esta referencia.',
    'fiatMarketStatus': 'Tasas fiat de ExchangeRate-API',
    'selectOutputOrRow':
        'Añádela como fila del cálculo o úsala como divisa de salida.',
    'settingsTitle': 'Ajustes',
    'settingsSubtitle': 'Apariencia, idioma, tasas, datos y atribución.',
    'preferencesTitle': 'Preferencias',
    'appearance': 'Apariencia',
    'appearanceDescription': 'El tema oscuro es el predeterminado. El claro mantiene la misma paleta serena.',
    'themeDark': 'Oscuro',
    'themeLight': 'Claro',
    'themeSystem': 'Sistema',
    'language': 'Idioma',
    'languageDescription':
        'La interfaz está disponible en ocho idiomas. La búsqueda también '
        'entiende nombres localizados, códigos ISO, símbolos y alias.',
    'settingsOutputDescription':
        'Cada total se expresa en esta divisa. Los precios de mercado la '
        'siguen cuando hay tasa disponible.',
    'settingsRatesDescription':
        'Las instantáneas en vivo y en caché se etiquetan por separado. '
        'Actualizar cambia fiat, cripto y mercados a la vez.',
    'marketOverview': 'Resumen del mercado',
    'storage': 'Almacenamiento',
    'storageDescription':
        'Preferencias, favoritos, conversiones rápidas e historial permanecen '
        'en este dispositivo. Las instantáneas se guardan para uso sin conexión.',
    'favoritesSavedOne': 'favorito guardado',
    'favoritesSavedMany': 'favoritos guardados',
    'historySavedOne': 'cálculo guardado',
    'historySavedMany': 'cálculos guardados',
    'attribution': 'Atribución',
    'fiatDataBy': 'Datos fiat de',
    'cryptoDataBy': 'datos cripto de',
    'dataDescription':
        'Las tasas son indicativas y no constituyen asesoramiento financiero. '
        'Los proveedores son independientes; Birimm no está afiliada a ellos.',
    'about': 'Acerca de Birimm',
    'aboutBody':
        'Birimm es una herramienta serena que reduce la aritmética con varias '
        'divisas a un total claro. Fiat, cripto, acciones, metales e índices se '
        'convierten mediante la misma referencia USD; las tasas ausentes nunca '
        'se inventan.',
    'closeSettings': 'Cerrar ajustes',
    'quickTitle': 'Conversión rápida',
    'quickSubtitle':
        'Un importe, dos activos, una respuesta inmediata. La calculadora '
        'avanzada está a un toque.',
    'quickTab': 'Rápida',
    'advancedTab': 'Avanzada',
    'quickCardTitle': 'Convertir',
    'quickAmountLabel': 'Importe',
    'quickFrom': 'De',
    'quickTo': 'A',
    'quickSwap': 'Intercambiar divisas',
    'quickResultLabel': 'Importe convertido',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Escribe una conversión',
    'quickParseHint': 'p. ej., 100 USD to EUR',
    'quickParseExamples': 'Prueba «5 manat kaç TL» o «10 gram gold to AZN».',
    'quickParseInvalid':
        'No se pudo leer la conversión. Incluye un importe y dos activos, por '
        'ejemplo «100 USD to EUR».',
    'quickParseAmbiguous': '«{tokens}» coincide con más de un activo. Elige uno en los selectores.',
    'quickRecent': 'Conversiones recientes',
    'quickNoRecent': 'Tus conversiones recientes aparecerán aquí.',
    'quickClearRecent': 'Borrar conversiones recientes',
    'quickUseInCalculator': 'Usar en la calculadora avanzada',
    'quickGold': 'Oro',
    'quickSilver': 'Plata',
    'quickMetals': 'Metales',
    'quickGram': 'gramo',
    'quickPerGram': 'por gramo',
    'quickNoRate': 'Falta una tasa para esta conversión. No se muestra ninguna estimación.',
    'quickSelectPrompt': 'Elige los activos de origen y destino.',
    'quickEquivalent': 'Convertido mediante la referencia USD.',
    'quickFavorites': 'Favoritos',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 g de oro → AZN',
    'quickAddedToCalculator':
        'La conversión se añadió a la calculadora avanzada.',
    'copy': 'Copiar',
    'copyDone': 'Copiado.',
    'assetsTitle': 'Acciones y metales',
    'assetsSubtitle': 'Grandes acciones internacionales, empresas del BIST, metales e índices.',
    'assetSearchHint': 'Buscar por nombre, ticker, bolsa o índice',
    'assetDelayNote':
        'Las cotizaciones pueden estar retrasadas. Se muestra la hora con cada '
        'precio; ningún valor se estima.',
    'assetSourceBy': 'Cotizaciones de Yahoo Finance',
    'assetUnavailableTitle':
        'Las cotizaciones de activos no están disponibles.',
    'assetUnavailableBody':
        'No se pudo contactar con el proveedor y no hay caché. No se muestran '
        'precios de relleno.',
    'assetCachedNote': 'Mostrando cotizaciones en caché de {time}.',
    'assetRefreshError': 'No se pudieron actualizar las cotizaciones. Se conservaron las existentes.',
    'assetPrice': 'Precio',
    'assetChange': 'Variación',
    'assetPreviousClose': 'Cierre anterior',
    'assetMarketTime': 'Hora de cotización',
    'assetExchange': 'Bolsa',
    'assetCurrency': 'Divisa de cotización',
    'assetUseInQuick': 'Convertir en Rápida',
    'assetNoMatches': 'Ningún activo coincide con esta búsqueda.',
    'assetDataProviderNote':
        'Los datos de activos los proporciona Yahoo Finance para uso personal '
        'y no comercial, y pueden estar retrasados. Verifica con tu bróker '
        'antes de operar.',
    'assetQuoteDelayed': 'Retrasado',
    'assetQuoteUnavailable': 'Sin cotización',
    'assetSectionMetals': 'Metales preciosos',
    'assetSectionIndices': 'Índices',
    'assetSectionStocks': 'Acciones',
    'assetPerGram': 'por gramo',
    'assetPerOunce': 'por onza troy',
    'assetRefresh': 'Actualizar cotizaciones',
    'aboutDeveloper': 'Acerca de y desarrollador',
    'developedBy': 'Desarrollado por',
    'versionLabelShort': 'Versión',
    'buildLabel': 'Compilación',
    'website': 'Sitio web',
    'repository': 'Repositorio',
    'dataSources': 'Fuentes de datos',
    'privacy': 'Privacidad',
    'privacyBody':
        'Sin cuentas, analítica ni seguimiento. Preferencias, favoritos, '
        'conversiones rápidas e historial permanecen en este dispositivo.',
    'viewRepository': 'Abrir el repositorio',
    'marketDataByYahoo': 'Datos de activos de Yahoo Finance',
    'brandAssets': 'Marca e iconos',
    'searchTry': 'Prueba otra ortografía, código ISO, símbolo o alias.',
  },
  AppLanguage.fr: {
    'appTagline': 'Additionnez le monde en un total clair.',
    'appDescription':
        'Une application calme centrée sur le calcul multi-devises. Fiat, '
        'crypto, actions, métaux et indices sont additionnés via une référence '
        'USD unique.',
    'navCalculator': 'Calculer',
    'navMarkets': 'Marchés',
    'navFavorites': 'Favoris',
    'navHistory': 'Historique',
    'navSettings': 'Réglages',
    'close': 'Fermer',
    'cancel': 'Annuler',
    'retry': 'Réessayer',
    'refresh': 'Actualiser',
    'refreshAll': 'Actualiser toutes les données',
    'updating': 'Mise à jour',
    'live': 'En direct',
    'cached': 'Cache',
    'unavailable': 'Indisponible',
    'updated': 'Mis à jour',
    'unknown': 'Inconnu',
    'loading': 'Chargement…',
    'clearSearch': 'Effacer la recherche',
    'save': 'Enregistrer',
    'delete': 'Supprimer',
    'remove': 'Retirer',
    'done': 'Terminé',
    'back': 'Retour',
    'add': 'Ajouter',
    'viewDetails': 'Voir les détails',
    'data': 'Données',
    'rate': 'Taux',
    'price': 'Prix',
    'fiat': 'Fiat',
    'crypto': 'Crypto',
    'fiatCurrencies': 'Devises fiat',
    'cryptoAssets': 'Actifs crypto',
    'searchCurrenciesHint': 'Rechercher devises et crypto',
    'searchByHint': 'Recherchez par code, nom, symbole ou alias.',
    'searchAssetsHint': 'Rechercher des actifs',
    'searchFiatHint': 'Rechercher des devises fiat',
    'noCurrencyMatches': 'Aucune devise ne correspond à « {query} ».',
    'addToFavorites': 'Ajouter aux favoris',
    'removeFromFavorites': 'Retirer des favoris',
    'onlyFavorites': 'Favoris uniquement',
    'removeRow': 'Retirer la ligne',
    'addRow': 'Ajouter une ligne',
    'clearRows': 'Effacer les lignes',
    'clearRowsTitle': 'Effacer toutes les lignes ?',
    'clearRowsBody':
        'Les montants du calcul sont effacés. L’historique n’est pas modifié.',
    'calculatorTitle': 'Calculer',
    'calculatorSubtitle':
        'Chaque ligne est convertie en USD, puis additionnée dans une seule '
        'devise de sortie.',
    'currenciesLabel': 'Devises',
    'amountHint': 'Montant',
    'currency': 'Devise',
    'outputCurrency': 'Devise de sortie',
    'outputLabel': 'Sortie',
    'inputsLabel': 'Entrées',
    'selectCurrency': 'Choisir une devise',
    'selectOutputCurrency': 'Choisir la devise de sortie',
    'result': 'Résultat',
    'resultEmpty': 'Saisissez un montant pour commencer.',
    'resultInvalid': 'Corrigez la ligne signalée.',
    'conversionNote':
        'Toutes les lignes sont d’abord converties en USD. Les devises brutes '
        'ne sont jamais additionnées directement.',
    'usdReferenceNote': 'L’USD est la référence unique de chaque taux.',
    'saveToHistory': 'Enregistrer dans l’historique',
    'calculationSaved': 'Calcul enregistré dans l’historique.',
    'calculationSaveFailed': 'Le calcul n’a pas pu être enregistré.',
    'nothingToSave': 'Saisissez un montant valide avant d’enregistrer.',
    'invalidAmount': 'Saisissez un nombre valide.',
    'amountTooLarge': 'Le montant est trop grand.',
    'resultTooLarge': 'Le résultat est trop grand pour être calculé.',
    'errorNoRate': 'Aucun taux n’est disponible pour {code}.',
    'rowEquivalent': '≈ {amount} {code} équivalent',
    'rowOne': 'ligne',
    'rowMany': 'lignes',
    'currencyOne': 'devise',
    'currencyMany': 'devises',
    'singleCurrency': 'Devise unique',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Taux',
    'fiatRates': 'Taux fiat',
    'cryptoPrices': 'Prix crypto',
    'marketData': 'Données de marché',
    'exchangeRates': 'Taux de change',
    'ratesAndData': 'Taux et données',
    'refreshing': 'Actualisation…',
    'snapshotSaved':
        'Dernier instantané : {time}. Mis en cache pour un usage hors ligne.',
    'noRateSnapshot': 'Aucun instantané de taux disponible.',
    'rateSnapshot': 'Instantané des taux',
    'ratesUnavailable': 'Les taux sont indisponibles. Les taux manquants ne sont jamais estimés.',
    'ratesUpdateError': 'Impossible d’actualiser les taux. Les données existantes sont conservées.',
    'cachedRatesLoadError': 'Impossible de charger les taux en cache.',
    'preferencesLoadError': 'Impossible de charger les préférences locales.',
    'preferencesSaveError': 'Impossible d’enregistrer les préférences.',
    'favoritesLoadError': 'Impossible de charger les favoris.',
    'favoritesSaveError': 'Impossible d’enregistrer les favoris.',
    'historyLoadError': 'Impossible de charger l’historique.',
    'historySaveError': 'Impossible d’enregistrer l’historique.',
    'linkOpenFailed': 'Impossible d’ouvrir le lien.',
    'favoritesTitle': 'Favoris',
    'favoritesSubtitle':
        'Vos devises et cryptos usuelles, avec les taux et prix actuels.',
    'favoriteCurrencies': 'Actifs favoris',
    'noFavoritesTitle': 'Aucun favori pour l’instant.',
    'noFavoritesBody': 'Ajoutez une étoile à un actif dans Marchés ou le sélecteur de devises.',
    'noFavoriteCurrencies':
        'Ajoutez une étoile à une devise dans le sélecteur pour la garder ici.',
    'browseMarkets': 'Parcourir les marchés',
    'addToCalculator': 'Ajouter au calcul',
    'addedCurrencyToCalculator': '{code} a été ajouté comme ligne de calcul.',
    'outputCurrencyChanged': 'Devise de sortie définie sur {code}.',
    'setAsOutput': 'Définir comme sortie',
    'noMarketQuote': 'Aucun prix de marché',
    'noRate': 'Aucun taux',
    'favoriteOne': 'favori',
    'favoriteMany': 'favoris',
    'favoritePricesNote': 'Les variations crypto sont sur 24 h ; les lignes fiat n’affichent pas de variation.',
    'historyTitle': 'Historique',
    'historySubtitle': 'Calculs enregistrés et l’instantané de taux utilisé.',
    'historyEmptyTitle': 'Aucun calcul enregistré.',
    'historyEmptyBody':
        'Enregistrez un résultat depuis le calcul, puis rouvrez-le ici.',
    'goToCalculator': 'Aller au calcul',
    'clearHistory': 'Effacer l’historique',
    'clearHistoryTitle': 'Effacer tout l’historique ?',
    'clearHistoryBodyOne':
        '1 calcul enregistré sera définitivement supprimé de cet appareil. '
        'Cette action est irréversible.',
    'clearHistoryBodyMany':
        '{count} calculs enregistrés seront définitivement supprimés de cet '
        'appareil. Cette action est irréversible.',
    'clearHistoryConfirm': 'Tout supprimer',
    'historyCleared': 'Historique effacé.',
    'historyOne': 'calcul',
    'historyMany': 'calculs',
    'storedResult': 'Résultat enregistré',
    'currentResult': 'Résultat actuel',
    'storedResultNote': 'Calculé avec les taux enregistrés à {time}.',
    'currentResultNote': 'Recalculé avec les taux disponibles maintenant.',
    'restoreToCalculator': 'Restaurer dans le calcul',
    'restoredToCalculator': 'Calcul restauré.',
    'deleteEntry': 'Supprimer l’entrée',
    'entryDeleted': 'Entrée supprimée.',
    'savedWithLiveRates': 'Enregistré avec des taux en direct',
    'savedWithCachedRates': 'Enregistré avec des taux en cache',
    'savedWithUnavailableRates': 'Sans instantané de taux',
    'calculationDetails': 'Détails du calcul',
    'currentRatesUnavailable': 'Recalcul impossible avec les taux actuels.',
    'historyRateSnapshotNote':
        'Le résultat enregistré ne change pas ; le résultat actuel utilise les '
        'taux en direct.',
    'marketsTitle': 'Marchés',
    'marketsSubtitle':
        'Crypto, fiat, métaux, actions et indices avec sources explicites.',
    'cryptoMarkets': 'Crypto',
    'fiatMarkets': 'Fiat',
    'assetsTab': 'Actions et métaux',
    'assetsLoaded': '{count} {word} chargés',
    'assetOne': 'actif',
    'assetMany': 'actifs',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Filtre',
    'filterAll': 'Tout',
    'filterTop100': 'Top 100',
    'filterPopular': 'Populaires',
    'filterGainers': 'En hausse',
    'filterLosers': 'En baisse',
    'filterFavorites': 'Favoris uniquement',
    'sortBy': 'Trier',
    'sortMarketCap': 'Capitalisation',
    'sortPrice': 'Prix',
    'sortChange': 'Variation 24 h',
    'sortName': 'Nom',
    'sortRate': 'Taux',
    'ascending': 'Croissant',
    'descending': 'Décroissant',
    'loadMore': 'Charger plus',
    'loadingMore': 'Chargement…',
    'marketUnavailableTitle': 'Les données de marché sont indisponibles.',
    'marketUnavailableBody': 'Connexion impossible et aucun cache. Les prix ne sont jamais inventés.',
    'marketEmpty': 'Le fournisseur n’a renvoyé aucun prix utilisable.',
    'marketRefreshError': 'L’actualisation du marché a échoué. Les prix actuels restent affichés.',
    'marketCachedNote': 'Prix en cache du {time}.',
    'marketPricesInOutput':
        'Les prix sont affichés dans la devise de sortie choisie.',
    'marketPricesInUsd':
        'Le taux de sortie est indisponible ; les prix sont affichés en USD.',
    'marketDataDisclaimer':
        'Les données de marché sont indicatives et ne constituent pas un '
        'conseil financier.',
    'marketsDataBy': 'Données par CoinGecko',
    'noMarketMatches': 'Aucun actif ne correspond à ces filtres.',
    'noFavoriteAssets':
        'Aucun actif crypto favori. Ajoutez une étoile à un actif.',
    'searchLoadedOnly':
        'La recherche couvre les {count} actifs chargés. Chargez la suite pour '
        'les autres.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Rien ne correspond à ce filtre.',
    'marketCap': 'Capitalisation',
    'volume24h': 'Volume 24 h',
    'change24h': '24 h',
    'high': 'Haut',
    'low': 'Bas',
    'periodChange': 'Variation sur la période',
    'chartTitle': 'Graphique de {name}',
    'chartLoading': 'Chargement du graphique…',
    'chartUnavailable': 'Données de graphique indisponibles pour cette plage.',
    'chartCachedNote': 'Graphique en cache affiché.',
    'chartError': 'Impossible d’actualiser le graphique.',
    'chartRetry': 'Réessayer le graphique',
    'chartRange': 'Plage',
    'chart24h': '24 h',
    'chart7d': '7 j',
    'chart30d': '30 j',
    'chartUsdNote':
        'Les prix du graphique sont affichés en USD depuis CoinGecko.',
    'viewChart': 'Voir le graphique',
    'referenceCurrency': 'Devise de référence',
    'selectReference': 'Choisir la devise de référence',
    'fiatReferenceNote': 'Les valeurs sont affichées pour 1 {reference}.',
    'fiatRateListNote':
        'Les taux fiat sont des données quotidiennes ; aucune variation 24 h.',
    'noFiatRates': 'Aucun taux fiat pour cette référence.',
    'fiatMarketStatus': 'Taux fiat par ExchangeRate-API',
    'selectOutputOrRow':
        'Ajoutez-la comme ligne de calcul ou comme devise de sortie.',
    'settingsTitle': 'Réglages',
    'settingsSubtitle': 'Apparence, langue, taux, données et attribution.',
    'preferencesTitle': 'Préférences',
    'appearance': 'Apparence',
    'appearanceDescription':
        'Le thème sombre est par défaut. Le thème clair garde la même palette.',
    'themeDark': 'Sombre',
    'themeLight': 'Clair',
    'themeSystem': 'Système',
    'language': 'Langue',
    'languageDescription':
        'L’interface est disponible en huit langues. La recherche comprend les '
        'noms localisés, codes ISO, symboles et alias.',
    'settingsOutputDescription':
        'Chaque total est exprimé dans cette devise. Les prix de marché la '
        'suivent lorsqu’un taux est disponible.',
    'settingsRatesDescription':
        'Les instantanés en direct et en cache sont étiquetés séparément. '
        'L’actualisation met à jour fiat, crypto et marchés ensemble.',
    'marketOverview': 'Aperçu du marché',
    'storage': 'Stockage',
    'storageDescription':
        'Préférences, favoris, conversions rapides et historique restent sur cet '
        'appareil. Les instantanés sont mis en cache pour un usage hors ligne.',
    'favoritesSavedOne': 'favori enregistré',
    'favoritesSavedMany': 'favoris enregistrés',
    'historySavedOne': 'calcul enregistré',
    'historySavedMany': 'calculs enregistrés',
    'attribution': 'Attribution',
    'fiatDataBy': 'Données fiat par',
    'cryptoDataBy': 'données crypto par',
    'dataDescription':
        'Les taux sont indicatifs et ne constituent pas un conseil financier. '
        'Les fournisseurs sont indépendants ; Birimm n’y est pas affiliée.',
    'about': 'À propos de Birimm',
    'aboutBody':
        'Birimm est un outil calme qui réduit les calculs multi-devises à un '
        'total clair. Fiat, crypto, actions, métaux et indices passent par la '
        'même référence USD ; les taux manquants ne sont jamais inventés.',
    'closeSettings': 'Fermer les réglages',
    'quickTitle': 'Conversion rapide',
    'quickSubtitle':
        'Un montant, deux actifs, une réponse immédiate. La calculatrice '
        'avancée est à un geste.',
    'quickTab': 'Rapide',
    'advancedTab': 'Avancée',
    'quickCardTitle': 'Convertir',
    'quickAmountLabel': 'Montant',
    'quickFrom': 'De',
    'quickTo': 'Vers',
    'quickSwap': 'Inverser les devises',
    'quickResultLabel': 'Montant converti',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Écrivez une conversion',
    'quickParseHint': 'ex. 100 USD to EUR',
    'quickParseExamples':
        'Essayez « 5 manat kaç TL » ou « 10 gram gold to AZN ».',
    'quickParseInvalid':
        'Conversion illisible. Indiquez un montant et deux actifs, par exemple '
        '« 100 USD to EUR ».',
    'quickParseAmbiguous': '« {tokens} » correspond à plusieurs actifs. Choisissez dans les sélecteurs.',
    'quickRecent': 'Conversions récentes',
    'quickNoRecent': 'Vos conversions récentes apparaîtront ici.',
    'quickClearRecent': 'Effacer les conversions récentes',
    'quickUseInCalculator': 'Utiliser dans la calculatrice avancée',
    'quickGold': 'Or',
    'quickSilver': 'Argent',
    'quickMetals': 'Métaux',
    'quickGram': 'gramme',
    'quickPerGram': 'par gramme',
    'quickNoRate': 'Un taux manque pour cette conversion. Aucune estimation n’est affichée.',
    'quickSelectPrompt': 'Choisissez les actifs source et cible.',
    'quickEquivalent': 'Converti via la référence USD.',
    'quickFavorites': 'Favoris',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 g d’or → AZN',
    'quickAddedToCalculator':
        'La conversion a été ajoutée à la calculatrice avancée.',
    'copy': 'Copier',
    'copyDone': 'Copié.',
    'assetsTitle': 'Actions et métaux',
    'assetsSubtitle':
        'Grandes actions internationales, sociétés du BIST, métaux et indices.',
    'assetSearchHint': 'Rechercher par nom, ticker, bourse ou indice',
    'assetDelayNote':
        'Les cotations peuvent être différées. L’heure est indiquée avec chaque '
        'prix ; aucune valeur n’est estimée.',
    'assetSourceBy': 'Cotations par Yahoo Finance',
    'assetUnavailableTitle': 'Les cotations d’actifs sont indisponibles.',
    'assetUnavailableBody': 'Fournisseur injoignable et aucun cache. Aucun prix fictif n’est affiché.',
    'assetCachedNote': 'Cotations en cache du {time}.',
    'assetRefreshError':
        'Impossible d’actualiser les cotations. Les anciennes sont conservées.',
    'assetPrice': 'Prix',
    'assetChange': 'Variation',
    'assetPreviousClose': 'Clôture précédente',
    'assetMarketTime': 'Heure de cotation',
    'assetExchange': 'Bourse',
    'assetCurrency': 'Devise de cotation',
    'assetUseInQuick': 'Convertir en Rapide',
    'assetNoMatches': 'Aucun actif ne correspond à cette recherche.',
    'assetDataProviderNote':
        'Les données d’actifs sont fournies par Yahoo Finance pour un usage '
        'personnel et non commercial, et peuvent être différées. Vérifiez avec '
        'votre courtier avant d’agir.',
    'assetQuoteDelayed': 'Différé',
    'assetQuoteUnavailable': 'Aucune cotation',
    'assetSectionMetals': 'Métaux précieux',
    'assetSectionIndices': 'Indices',
    'assetSectionStocks': 'Actions',
    'assetPerGram': 'par gramme',
    'assetPerOunce': 'par once troy',
    'assetRefresh': 'Actualiser les cotations',
    'aboutDeveloper': 'À propos et développeur',
    'developedBy': 'Développé par',
    'versionLabelShort': 'Version',
    'buildLabel': 'Build',
    'website': 'Site web',
    'repository': 'Dépôt source',
    'dataSources': 'Sources de données',
    'privacy': 'Confidentialité',
    'privacyBody':
        'Aucun compte, analytics ni suivi. Préférences, favoris, conversions '
        'rapides et historique restent sur cet appareil.',
    'viewRepository': 'Ouvrir le dépôt',
    'marketDataByYahoo': 'Données d’actifs par Yahoo Finance',
    'brandAssets': 'Marque et icônes',
    'searchTry':
        'Essayez une autre orthographe, un code ISO, un symbole ou un alias.',
  },
  AppLanguage.zh: {
    'appTagline': '把世界加总成一个清晰的结果。',
    'appDescription':
        '一款安静、以计算为核心的多币种应用。法币、加密货币、股票、金属和'
        '指数都通过同一个美元基准换算后相加。',
    'navCalculator': '计算',
    'navMarkets': '行情',
    'navFavorites': '收藏',
    'navHistory': '历史',
    'navSettings': '设置',
    'close': '关闭',
    'cancel': '取消',
    'retry': '重试',
    'refresh': '刷新',
    'refreshAll': '刷新全部数据',
    'updating': '正在更新',
    'live': '实时',
    'cached': '缓存',
    'unavailable': '不可用',
    'updated': '已更新',
    'unknown': '未知',
    'loading': '加载中…',
    'clearSearch': '清除搜索',
    'save': '保存',
    'delete': '删除',
    'remove': '移除',
    'done': '完成',
    'back': '返回',
    'add': '添加',
    'viewDetails': '查看详情',
    'data': '数据',
    'rate': '汇率',
    'price': '价格',
    'fiat': '法币',
    'crypto': '加密货币',
    'fiatCurrencies': '法币',
    'cryptoAssets': '加密资产',
    'searchCurrenciesHint': '搜索货币和加密货币',
    'searchByHint': '按代码、名称、符号或别名搜索。',
    'searchAssetsHint': '搜索资产',
    'searchFiatHint': '搜索法币',
    'noCurrencyMatches': '没有与“{query}”匹配的货币。',
    'addToFavorites': '加入收藏',
    'removeFromFavorites': '取消收藏',
    'onlyFavorites': '仅收藏',
    'removeRow': '删除行',
    'addRow': '添加行',
    'clearRows': '清空行',
    'clearRowsTitle': '清空所有行？',
    'clearRowsBody': '计算中的金额将被清空，历史记录不受影响。',
    'calculatorTitle': '计算',
    'calculatorSubtitle': '每一行先换算为美元，再汇总到一个输出货币中。',
    'currenciesLabel': '货币',
    'amountHint': '金额',
    'currency': '货币',
    'outputCurrency': '输出货币',
    'outputLabel': '输出',
    'inputsLabel': '输入',
    'selectCurrency': '选择货币',
    'selectOutputCurrency': '选择输出货币',
    'result': '结果',
    'resultEmpty': '输入金额开始计算。',
    'resultInvalid': '请修正高亮的行。',
    'conversionNote': '所有行会先换算成美元，原始货币绝不会直接相加。',
    'usdReferenceNote': '美元是每种汇率的唯一基准。',
    'saveToHistory': '保存到历史',
    'calculationSaved': '计算已保存到历史。',
    'calculationSaveFailed': '无法将计算保存到历史。',
    'nothingToSave': '保存前请输入有效金额。',
    'invalidAmount': '请输入有效数字。',
    'amountTooLarge': '金额过大。',
    'resultTooLarge': '结果过大，无法计算。',
    'errorNoRate': '没有 {code} 的汇率。',
    'rowEquivalent': '≈ {amount} {code} 等值',
    'rowOne': '行',
    'rowMany': '行',
    'currencyOne': '种货币',
    'currencyMany': '种货币',
    'singleCurrency': '单一货币',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': '汇率',
    'fiatRates': '法币汇率',
    'cryptoPrices': '加密货币价格',
    'marketData': '市场数据',
    'exchangeRates': '汇率',
    'ratesAndData': '汇率与数据',
    'refreshing': '正在刷新…',
    'snapshotSaved': '最新快照：{time}。已缓存以便离线使用。',
    'noRateSnapshot': '尚无汇率快照。',
    'rateSnapshot': '汇率快照',
    'ratesUnavailable': '汇率不可用。缺失的汇率绝不会被估算。',
    'ratesUpdateError': '无法更新汇率，已保留现有数据。',
    'cachedRatesLoadError': '无法加载缓存汇率。',
    'preferencesLoadError': '无法加载本地偏好设置。',
    'preferencesSaveError': '无法在本地保存偏好设置。',
    'favoritesLoadError': '无法加载收藏。',
    'favoritesSaveError': '无法在本地保存收藏。',
    'historyLoadError': '无法加载计算历史。',
    'historySaveError': '无法在本地保存计算历史。',
    'linkOpenFailed': '无法打开链接。',
    'favoritesTitle': '收藏',
    'favoritesSubtitle': '常用法币和加密货币，附当前汇率和价格。',
    'favoriteCurrencies': '收藏资产',
    'noFavoritesTitle': '还没有收藏。',
    'noFavoritesBody': '在行情或货币选择器中点击星标。',
    'noFavoriteCurrencies': '在选择器中点击星标即可收藏货币。',
    'browseMarkets': '浏览行情',
    'addToCalculator': '加入计算',
    'addedCurrencyToCalculator': '{code} 已作为一行加入计算。',
    'outputCurrencyChanged': '输出货币已设为 {code}。',
    'setAsOutput': '设为输出',
    'noMarketQuote': '无市场价格',
    'noRate': '无汇率',
    'favoriteOne': '个收藏',
    'favoriteMany': '个收藏',
    'favoritePricesNote': '加密货币变动为 24 小时；法币行不显示变动。',
    'historyTitle': '历史',
    'historySubtitle': '已保存的计算及其使用的汇率快照。',
    'historyEmptyTitle': '还没有保存的计算。',
    'historyEmptyBody': '在计算中保存结果，然后在这里重新打开。',
    'goToCalculator': '前往计算',
    'clearHistory': '清空历史',
    'clearHistoryTitle': '清空所有历史？',
    'clearHistoryBodyOne': '1 条已保存的计算将从此设备永久删除，无法撤销。',
    'clearHistoryBodyMany': '{count} 条已保存的计算将从此设备永久删除，无法撤销。',
    'clearHistoryConfirm': '全部删除',
    'historyCleared': '历史已清空。',
    'historyOne': '条计算',
    'historyMany': '条计算',
    'storedResult': '已保存结果',
    'currentResult': '当前结果',
    'storedResultNote': '使用 {time} 保存的汇率计算。',
    'currentResultNote': '使用当前可用汇率重新计算。',
    'restoreToCalculator': '恢复到计算',
    'restoredToCalculator': '计算已恢复。',
    'deleteEntry': '删除记录',
    'entryDeleted': '记录已删除。',
    'savedWithLiveRates': '使用实时汇率保存',
    'savedWithCachedRates': '使用缓存汇率保存',
    'savedWithUnavailableRates': '无汇率快照',
    'calculationDetails': '计算详情',
    'currentRatesUnavailable': '无法使用当前汇率重新计算。',
    'historyRateSnapshotNote': '已保存结果不变；当前结果使用实时汇率。',
    'marketsTitle': '行情',
    'marketsSubtitle': '加密货币、法币、金属、股票和指数，来源清晰标注。',
    'cryptoMarkets': '加密货币',
    'fiatMarkets': '法币',
    'assetsTab': '股票与金属',
    'assetsLoaded': '已加载 {count} 个{word}',
    'assetOne': '资产',
    'assetMany': '资产',
    'currenciesLoaded': '{count} 种{word}',
    'filter': '筛选',
    'filterAll': '全部',
    'filterTop100': '前 100',
    'filterPopular': '热门',
    'filterGainers': '上涨',
    'filterLosers': '下跌',
    'filterFavorites': '仅收藏',
    'sortBy': '排序',
    'sortMarketCap': '市值',
    'sortPrice': '价格',
    'sortChange': '24 小时变动',
    'sortName': '名称',
    'sortRate': '汇率',
    'ascending': '升序',
    'descending': '降序',
    'loadMore': '加载更多',
    'loadingMore': '正在加载更多…',
    'marketUnavailableTitle': '市场数据不可用。',
    'marketUnavailableBody': '无法连接且没有缓存。价格绝不会被编造。',
    'marketEmpty': '数据提供方未返回可用价格。',
    'marketRefreshError': '行情刷新失败，现有价格继续显示。',
    'marketCachedNote': '正在显示 {time} 的缓存价格。',
    'marketPricesInOutput': '价格以所选输出货币显示。',
    'marketPricesInUsd': '输出汇率不可用；价格以美元显示。',
    'marketDataDisclaimer': '市场数据仅供参考，不构成投资建议。',
    'marketsDataBy': '数据来自 CoinGecko',
    'noMarketMatches': '没有符合筛选条件的资产。',
    'noFavoriteAssets': '还没有收藏加密资产。点击星标收藏。',
    'searchLoadedOnly': '搜索范围是已加载的 {count} 个资产。加载更多以查看其余资产。',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': '没有符合此筛选的结果。',
    'marketCap': '市值',
    'volume24h': '24 小时成交额',
    'change24h': '24 小时',
    'high': '最高',
    'low': '最低',
    'periodChange': '区间变动',
    'chartTitle': '{name} 价格图',
    'chartLoading': '正在加载图表…',
    'chartUnavailable': '此区间没有图表数据。',
    'chartCachedNote': '正在显示缓存图表。',
    'chartError': '无法更新图表。',
    'chartRetry': '重试图表',
    'chartRange': '区间',
    'chart24h': '24 小时',
    'chart7d': '7 天',
    'chart30d': '30 天',
    'chartUsdNote': '图表价格来自 CoinGecko，以美元显示。',
    'viewChart': '查看图表',
    'referenceCurrency': '参考货币',
    'selectReference': '选择参考货币',
    'fiatReferenceNote': '数值表示 1 {reference} 可兑换的金额。',
    'fiatRateListNote': '法币汇率为提供方每日数据，不显示 24 小时变动。',
    'noFiatRates': '此参考货币没有法币汇率。',
    'fiatMarketStatus': '法币汇率来自 ExchangeRate-API',
    'selectOutputOrRow': '作为计算行添加，或设为输出货币。',
    'settingsTitle': '设置',
    'settingsSubtitle': '外观、语言、汇率、数据和来源。',
    'preferencesTitle': '偏好设置',
    'appearance': '外观',
    'appearanceDescription': '默认使用深色主题，浅色主题保持相同的柔和色调。',
    'themeDark': '深色',
    'themeLight': '浅色',
    'themeSystem': '跟随系统',
    'language': '语言',
    'languageDescription': '界面支持八种语言。货币搜索也支持本地名称、ISO 代码、符号和别名。',
    'settingsOutputDescription': '所有合计以该货币表示。有汇率时，市场价格也会跟随该货币。',
    'settingsRatesDescription': '实时和缓存快照分别标注。刷新会同时更新法币、加密货币和行情页面。',
    'marketOverview': '市场概览',
    'storage': '存储',
    'storageDescription': '偏好设置、收藏、快速换算和历史记录保存在本设备。汇率和市场快照会缓存以供离线使用。',
    'favoritesSavedOne': '个收藏已保存',
    'favoritesSavedMany': '个收藏已保存',
    'historySavedOne': '条计算已保存',
    'historySavedMany': '条计算已保存',
    'attribution': '来源说明',
    'fiatDataBy': '法币数据来自',
    'cryptoDataBy': '加密货币数据来自',
    'dataDescription': '汇率仅供参考，不构成投资建议。数据提供方独立运营，Birimm 与其无关联。',
    'about': '关于 Birimm',
    'aboutBody':
        'Birimm 是一款安静的工具，将多币种计算汇成一个清晰结果。法币、'
        '加密货币、股票、金属和指数都通过同一个美元基准换算；缺失的汇率'
        '绝不会被编造。',
    'closeSettings': '关闭设置',
    'quickTitle': '快速换算',
    'quickSubtitle': '一个金额、两种资产、立即得到答案。完整分行计算器只需一次点击。',
    'quickTab': '快速',
    'advancedTab': '高级',
    'quickCardTitle': '换算',
    'quickAmountLabel': '金额',
    'quickFrom': '从',
    'quickTo': '到',
    'quickSwap': '交换货币',
    'quickResultLabel': '换算金额',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': '输入换算',
    'quickParseHint': '例如 100 USD to EUR',
    'quickParseExamples': '试试“5 manat kaç TL”或“10 gram gold to AZN”。',
    'quickParseInvalid': '无法识别该换算。请输入金额和两种资产，例如“100 USD to EUR”。',
    'quickParseAmbiguous': '“{tokens}”匹配多个资产。请在选择器中选择。',
    'quickRecent': '最近换算',
    'quickNoRecent': '最近的换算会显示在这里。',
    'quickClearRecent': '清除最近换算',
    'quickUseInCalculator': '在高级计算器中使用',
    'quickGold': '黄金',
    'quickSilver': '白银',
    'quickMetals': '金属',
    'quickGram': '克',
    'quickPerGram': '每克',
    'quickNoRate': '此换算缺少汇率，不显示任何估算值。',
    'quickSelectPrompt': '选择来源资产和目标资产。',
    'quickEquivalent': '通过美元基准换算。',
    'quickFavorites': '收藏',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 克黄金 → AZN',
    'quickAddedToCalculator': '换算已添加到高级计算器。',
    'copy': '复制',
    'copyDone': '已复制。',
    'assetsTitle': '股票与金属',
    'assetsSubtitle': '主要国际股票、BIST 公司、金属和指数。',
    'assetSearchHint': '按名称、代码、交易所或指数搜索',
    'assetDelayNote': '报价可能延迟。每个价格都会显示时间；不会估算任何数值。',
    'assetSourceBy': '报价来自 Yahoo Finance',
    'assetUnavailableTitle': '资产报价不可用。',
    'assetUnavailableBody': '无法连接报价提供方且没有缓存。不会显示占位价格。',
    'assetCachedNote': '正在显示 {time} 的缓存资产报价。',
    'assetRefreshError': '无法刷新资产报价，已保留现有报价。',
    'assetPrice': '价格',
    'assetChange': '变动',
    'assetPreviousClose': '前收盘',
    'assetMarketTime': '报价时间',
    'assetExchange': '交易所',
    'assetCurrency': '报价货币',
    'assetUseInQuick': '在快速换算中使用',
    'assetNoMatches': '没有符合搜索的资产。',
    'assetDataProviderNote':
        '资产数据由 Yahoo Finance 提供，仅供个人非商业使用，可能延迟。操作前请向经纪商核实。',
    'assetQuoteDelayed': '延迟',
    'assetQuoteUnavailable': '无报价',
    'assetSectionMetals': '贵金属',
    'assetSectionIndices': '指数',
    'assetSectionStocks': '股票',
    'assetPerGram': '每克',
    'assetPerOunce': '每金衡盎司',
    'assetRefresh': '刷新资产报价',
    'aboutDeveloper': '关于与开发者',
    'developedBy': '开发者',
    'versionLabelShort': '版本',
    'buildLabel': '构建',
    'website': '网站',
    'repository': '源代码仓库',
    'dataSources': '数据来源',
    'privacy': '隐私',
    'privacyBody': '没有账户、分析或跟踪。偏好设置、收藏、快速换算和历史记录都保存在本设备。',
    'viewRepository': '打开仓库',
    'marketDataByYahoo': '资产数据来自 Yahoo Finance',
    'brandAssets': '品牌与图标',
    'searchTry': '请尝试其他拼写、ISO 代码、符号或别名。',
  },
  AppLanguage.ja: {
    'appTagline': '世界をひとつの明確な合計に。',
    'appDescription':
        '静かな計算優先の多通貨アプリ。法定通貨、暗号資産、株式、金属、'
        '指数をひとつのUSD基準で換算して合計します。',
    'navCalculator': '計算',
    'navMarkets': 'マーケット',
    'navFavorites': 'お気に入り',
    'navHistory': '履歴',
    'navSettings': '設定',
    'close': '閉じる',
    'cancel': 'キャンセル',
    'retry': '再試行',
    'refresh': '更新',
    'refreshAll': 'すべてのデータを更新',
    'updating': '更新中',
    'live': 'ライブ',
    'cached': 'キャッシュ',
    'unavailable': '利用不可',
    'updated': '更新済み',
    'unknown': '不明',
    'loading': '読み込み中…',
    'clearSearch': '検索をクリア',
    'save': '保存',
    'delete': '削除',
    'remove': '外す',
    'done': '完了',
    'back': '戻る',
    'add': '追加',
    'viewDetails': '詳細を見る',
    'data': 'データ',
    'rate': 'レート',
    'price': '価格',
    'fiat': '法定通貨',
    'crypto': '暗号資産',
    'fiatCurrencies': '法定通貨',
    'cryptoAssets': '暗号資産',
    'searchCurrenciesHint': '通貨と暗号資産を検索',
    'searchByHint': 'コード、名前、記号、別名で検索できます。',
    'searchAssetsHint': '資産を検索',
    'searchFiatHint': '法定通貨を検索',
    'noCurrencyMatches': '「{query}」に一致する通貨はありません。',
    'addToFavorites': 'お気に入りに追加',
    'removeFromFavorites': 'お気に入りから外す',
    'onlyFavorites': 'お気に入りのみ',
    'removeRow': '行を削除',
    'addRow': '行を追加',
    'clearRows': '行をクリア',
    'clearRowsTitle': 'すべての行をクリアしますか？',
    'clearRowsBody': '計算の金額がクリアされます。履歴は影響を受けません。',
    'calculatorTitle': '計算',
    'calculatorSubtitle': '各行をUSDに換算し、ひとつの出力通貨で合計します。',
    'currenciesLabel': '通貨',
    'amountHint': '金額',
    'currency': '通貨',
    'outputCurrency': '出力通貨',
    'outputLabel': '出力',
    'inputsLabel': '入力',
    'selectCurrency': '通貨を選択',
    'selectOutputCurrency': '出力通貨を選択',
    'result': '結果',
    'resultEmpty': '金額を入力して開始してください。',
    'resultInvalid': 'ハイライトされた行を修正してください。',
    'conversionNote': 'すべての行はまずUSDに換算されます。異なる通貨をそのまま足すことはありません。',
    'usdReferenceNote': 'USDがすべてのレートの唯一の基準です。',
    'saveToHistory': '履歴に保存',
    'calculationSaved': '計算を履歴に保存しました。',
    'calculationSaveFailed': '計算を履歴に保存できませんでした。',
    'nothingToSave': '保存する前に有効な金額を入力してください。',
    'invalidAmount': '有効な数値を入力してください。',
    'amountTooLarge': '金額が大きすぎます。',
    'resultTooLarge': '結果が大きすぎて計算できません。',
    'errorNoRate': '{code}のレートがありません。',
    'rowEquivalent': '≈ {amount} {code} 相当',
    'rowOne': '行',
    'rowMany': '行',
    'currencyOne': '通貨',
    'currencyMany': '通貨',
    'singleCurrency': '単一通貨',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'レート',
    'fiatRates': '法定通貨レート',
    'cryptoPrices': '暗号資産価格',
    'marketData': 'マーケットデータ',
    'exchangeRates': '為替レート',
    'ratesAndData': 'レートとデータ',
    'refreshing': '更新中…',
    'snapshotSaved': '最新スナップショット：{time}。オフライン用にキャッシュされます。',
    'noRateSnapshot': 'レートのスナップショットはまだありません。',
    'rateSnapshot': 'レートスナップショット',
    'ratesUnavailable': 'レートを利用できません。欠けているレートは推定しません。',
    'ratesUpdateError': 'レートを更新できませんでした。既存データを保持しています。',
    'cachedRatesLoadError': 'キャッシュされたレートを読み込めませんでした。',
    'preferencesLoadError': 'ローカル設定を読み込めませんでした。',
    'preferencesSaveError': '設定をこの端末に保存できませんでした。',
    'favoritesLoadError': 'お気に入りを読み込めませんでした。',
    'favoritesSaveError': 'お気に入りをこの端末に保存できませんでした。',
    'historyLoadError': '計算履歴を読み込めませんでした。',
    'historySaveError': '計算履歴をこの端末に保存できませんでした。',
    'linkOpenFailed': 'リンクを開けませんでした。',
    'favoritesTitle': 'お気に入り',
    'favoritesSubtitle': 'よく使う法定通貨と暗号資産を現在のレートと価格で。',
    'favoriteCurrencies': 'お気に入り資産',
    'noFavoritesTitle': 'お気に入りはまだありません。',
    'noFavoritesBody': 'マーケットまたは通貨ピッカーで星をタップしてください。',
    'noFavoriteCurrencies': 'ピッカーで通貨の星をタップするとここに残ります。',
    'browseMarkets': 'マーケットを見る',
    'addToCalculator': '計算に追加',
    'addedCurrencyToCalculator': '{code}を通貨行として追加しました。',
    'outputCurrencyChanged': '出力通貨を{code}に設定しました。',
    'setAsOutput': '出力に設定',
    'noMarketQuote': '市場価格なし',
    'noRate': 'レートなし',
    'favoriteOne': '件のお気に入り',
    'favoriteMany': '件のお気に入り',
    'favoritePricesNote': '暗号資産の変動は24時間です。法定通貨行には変動がありません。',
    'historyTitle': '履歴',
    'historySubtitle': '保存した計算と、使用したレートスナップショット。',
    'historyEmptyTitle': '保存した計算はまだありません。',
    'historyEmptyBody': '計算画面で結果を保存し、ここで開き直せます。',
    'goToCalculator': '計算へ移動',
    'clearHistory': '履歴をクリア',
    'clearHistoryTitle': 'すべての履歴を削除しますか？',
    'clearHistoryBodyOne': '保存した計算1件をこの端末から完全に削除します。元に戻せません。',
    'clearHistoryBodyMany': '保存した計算{count}件をこの端末から完全に削除します。元に戻せません。',
    'clearHistoryConfirm': 'すべて削除',
    'historyCleared': '履歴をクリアしました。',
    'historyOne': '件の計算',
    'historyMany': '件の計算',
    'storedResult': '保存された結果',
    'currentResult': '現在の結果',
    'storedResultNote': '{time}に保存されたレートで計算。',
    'currentResultNote': '現在利用できるレートで再計算。',
    'restoreToCalculator': '計算に復元',
    'restoredToCalculator': '計算を復元しました。',
    'deleteEntry': '項目を削除',
    'entryDeleted': '項目を削除しました。',
    'savedWithLiveRates': 'ライブレートで保存',
    'savedWithCachedRates': 'キャッシュレートで保存',
    'savedWithUnavailableRates': 'レートスナップショットなし',
    'calculationDetails': '計算の詳細',
    'currentRatesUnavailable': '現在のレートでは再計算できません。',
    'historyRateSnapshotNote': '保存された結果は変わりません。現在の結果はライブレートを使用します。',
    'marketsTitle': 'マーケット',
    'marketsSubtitle': '暗号資産、法定通貨、金属、株式、指数を出典付きで表示。',
    'cryptoMarkets': '暗号資産',
    'fiatMarkets': '法定通貨',
    'assetsTab': '株式と金属',
    'assetsLoaded': '{count}{word}を読み込み済み',
    'assetOne': '件の資産',
    'assetMany': '件の資産',
    'currenciesLoaded': '{count}{word}',
    'filter': 'フィルター',
    'filterAll': 'すべて',
    'filterTop100': 'トップ100',
    'filterPopular': '人気',
    'filterGainers': '上昇',
    'filterLosers': '下落',
    'filterFavorites': 'お気に入りのみ',
    'sortBy': '並び替え',
    'sortMarketCap': '時価総額',
    'sortPrice': '価格',
    'sortChange': '24時間変動',
    'sortName': '名前',
    'sortRate': 'レート',
    'ascending': '昇順',
    'descending': '降順',
    'loadMore': 'さらに読み込む',
    'loadingMore': 'さらに読み込み中…',
    'marketUnavailableTitle': 'マーケットデータを利用できません。',
    'marketUnavailableBody': '接続できずキャッシュもありません。価格を捏造することはありません。',
    'marketEmpty': '提供元から利用可能な価格が返されませんでした。',
    'marketRefreshError': 'マーケットの更新に失敗しました。現在の価格を保持しています。',
    'marketCachedNote': '{time}のキャッシュ価格を表示しています。',
    'marketPricesInOutput': '価格は選択した出力通貨で表示されます。',
    'marketPricesInUsd': '出力レートが利用できないため、価格はUSDで表示されます。',
    'marketDataDisclaimer': 'マーケットデータは参考情報であり、投資助言ではありません。',
    'marketsDataBy': 'データ提供：CoinGecko',
    'noMarketMatches': 'フィルターに一致する資産はありません。',
    'noFavoriteAssets': 'お気に入りの暗号資産はまだありません。星をタップしてください。',
    'searchLoadedOnly': '検索対象は読み込み済みの{count}件です。残りはさらに読み込んでください。',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'このフィルターに一致するものはありません。',
    'marketCap': '時価総額',
    'volume24h': '24時間出来高',
    'change24h': '24時間',
    'high': '高値',
    'low': '安値',
    'periodChange': '期間変動',
    'chartTitle': '{name}の価格チャート',
    'chartLoading': 'チャートを読み込み中…',
    'chartUnavailable': 'この期間のチャートデータはありません。',
    'chartCachedNote': 'キャッシュされたチャートを表示しています。',
    'chartError': 'チャートを更新できませんでした。',
    'chartRetry': 'チャートを再試行',
    'chartRange': '期間',
    'chart24h': '24時間',
    'chart7d': '7日',
    'chart30d': '30日',
    'chartUsdNote': 'チャート価格はCoinGeckoのUSD表示です。',
    'viewChart': 'チャートを見る',
    'referenceCurrency': '基準通貨',
    'selectReference': '基準通貨を選択',
    'fiatReferenceNote': '値は1 {reference}あたりの金額です。',
    'fiatRateListNote': '法定通貨レートは提供元の日次データです。24時間変動は表示しません。',
    'noFiatRates': 'この基準通貨の法定通貨レートはありません。',
    'fiatMarketStatus': '法定通貨レート提供：ExchangeRate-API',
    'selectOutputOrRow': '計算行として追加するか、出力通貨に設定します。',
    'settingsTitle': '設定',
    'settingsSubtitle': '外観、言語、レート、データ、出典情報。',
    'preferencesTitle': '環境設定',
    'appearance': '外観',
    'appearanceDescription': '既定はダークテーマです。ライトテーマも同じ落ち着いた配色です。',
    'themeDark': 'ダーク',
    'themeLight': 'ライト',
    'themeSystem': 'システム',
    'language': '言語',
    'languageDescription': 'インターフェースは8言語に対応しています。通貨検索も現地語名、ISOコード、記号、別名を理解します。',
    'settingsOutputDescription': 'すべての合計はこの通貨で表示されます。レートがあれば市場価格もこの通貨に従います。',
    'settingsRatesDescription':
        'ライブとキャッシュのスナップショットは別々に表示されます。更新は法定通貨、暗号資産、マーケットをまとめて行います。',
    'marketOverview': 'マーケット概要',
    'storage': 'ストレージ',
    'storageDescription':
        '設定、お気に入り、クイック換算、履歴はこの端末に保存されます。レートとマーケットのスナップショットはオフライン用にキャッシュされます。',
    'favoritesSavedOne': '件のお気に入りを保存',
    'favoritesSavedMany': '件のお気に入りを保存',
    'historySavedOne': '件の計算を保存',
    'historySavedMany': '件の計算を保存',
    'attribution': '出典',
    'fiatDataBy': '法定通貨データ：',
    'cryptoDataBy': '暗号資産データ：',
    'dataDescription': 'レートは参考情報であり投資助言ではありません。提供元は独立しており、Birimmは提携していません。',
    'about': 'Birimmについて',
    'aboutBody':
        'Birimmは多通貨の計算をひとつの明確な合計にまとめる静かなツールです。'
        '法定通貨、暗号資産、株式、金属、指数は同じUSD基準で換算され、'
        '欠けているレートは決して捏造されません。',
    'closeSettings': '設定を閉じる',
    'quickTitle': 'クイック換算',
    'quickSubtitle': '金額ひとつ、資産ふたつ、すぐに答え。本格的な行計算はワンタップ先に。',
    'quickTab': 'クイック',
    'advancedTab': '詳細',
    'quickCardTitle': '換算',
    'quickAmountLabel': '金額',
    'quickFrom': 'から',
    'quickTo': 'へ',
    'quickSwap': '通貨を入れ替え',
    'quickResultLabel': '換算額',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': '換算を入力',
    'quickParseHint': '例：100 USD to EUR',
    'quickParseExamples': '「5 manat kaç TL」や「10 gram gold to AZN」を試してください。',
    'quickParseInvalid': '換算を読み取れませんでした。金額と2つの資産を入力してください（例：「100 USD to EUR」）。',
    'quickParseAmbiguous': '「{tokens}」は複数の資産に一致します。ピッカーから選択してください。',
    'quickRecent': '最近の換算',
    'quickNoRecent': '最近の換算がここに表示されます。',
    'quickClearRecent': '最近の換算をクリア',
    'quickUseInCalculator': '詳細計算で使う',
    'quickGold': '金',
    'quickSilver': '銀',
    'quickMetals': '金属',
    'quickGram': 'グラム',
    'quickPerGram': '1グラムあたり',
    'quickNoRate': 'この換算に必要なレートがありません。推定値は表示しません。',
    'quickSelectPrompt': '換算元と換算先の資産を選択してください。',
    'quickEquivalent': 'USD基準で換算。',
    'quickFavorites': 'お気に入り',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10gの金 → AZN',
    'quickAddedToCalculator': '換算を詳細計算に追加しました。',
    'copy': 'コピー',
    'copyDone': 'コピーしました。',
    'assetsTitle': '株式と金属',
    'assetsSubtitle': '主要な国際株式、BIST企業、金属、指数。',
    'assetSearchHint': '名前、ティッカー、取引所、指数で検索',
    'assetDelayNote': '価格は遅延する場合があります。各価格には時刻が表示され、値の推定は行いません。',
    'assetSourceBy': '価格提供：Yahoo Finance',
    'assetUnavailableTitle': '資産価格を利用できません。',
    'assetUnavailableBody': '提供元に接続できずキャッシュもありません。仮の価格は表示しません。',
    'assetCachedNote': '{time}のキャッシュ資産価格を表示しています。',
    'assetRefreshError': '資産価格を更新できませんでした。既存の価格を保持しています。',
    'assetPrice': '価格',
    'assetChange': '変動',
    'assetPreviousClose': '前日終値',
    'assetMarketTime': '価格時刻',
    'assetExchange': '取引所',
    'assetCurrency': '価格通貨',
    'assetUseInQuick': 'クイック換算で使う',
    'assetNoMatches': 'この検索に一致する資産はありません。',
    'assetDataProviderNote':
        '資産データは個人・非商用利用向けにYahoo Financeが提供しており、遅延する場合があります。取引前にブローカーで確認してください。',
    'assetQuoteDelayed': '遅延',
    'assetQuoteUnavailable': '価格なし',
    'assetSectionMetals': '貴金属',
    'assetSectionIndices': '指数',
    'assetSectionStocks': '株式',
    'assetPerGram': '1グラムあたり',
    'assetPerOunce': '1トロイオンスあたり',
    'assetRefresh': '資産価格を更新',
    'aboutDeveloper': 'アプリと開発者',
    'developedBy': '開発',
    'versionLabelShort': 'バージョン',
    'buildLabel': 'ビルド',
    'website': 'ウェブサイト',
    'repository': 'ソースリポジトリ',
    'dataSources': 'データ提供元',
    'privacy': 'プライバシー',
    'privacyBody': 'アカウント、分析、追跡はありません。設定、お気に入り、クイック換算、履歴はこの端末に残ります。',
    'viewRepository': 'リポジトリを開く',
    'marketDataByYahoo': '資産データ：Yahoo Finance',
    'brandAssets': 'ブランドとアイコン',
    'searchTry': '別の綴り、ISOコード、記号、別名を試してください。',
  },
  AppLanguage.ptBr: {
    'appTagline': 'Some o mundo em um total claro.',
    'appDescription':
        'Um app tranquilo, focado em cálculos com várias moedas. Fiat, cripto, '
        'ações, metais e índices são somados por uma única referência em USD.',
    'navCalculator': 'Calcular',
    'navMarkets': 'Mercados',
    'navFavorites': 'Favoritos',
    'navHistory': 'Histórico',
    'navSettings': 'Ajustes',
    'close': 'Fechar',
    'cancel': 'Cancelar',
    'retry': 'Tentar novamente',
    'refresh': 'Atualizar',
    'refreshAll': 'Atualizar todos os dados',
    'updating': 'Atualizando',
    'live': 'Ao vivo',
    'cached': 'Cache',
    'unavailable': 'Indisponível',
    'updated': 'Atualizado',
    'unknown': 'Desconhecido',
    'loading': 'Carregando…',
    'clearSearch': 'Limpar busca',
    'save': 'Salvar',
    'delete': 'Excluir',
    'remove': 'Remover',
    'done': 'Concluído',
    'back': 'Voltar',
    'add': 'Adicionar',
    'viewDetails': 'Ver detalhes',
    'data': 'Dados',
    'rate': 'Taxa',
    'price': 'Preço',
    'fiat': 'Fiat',
    'crypto': 'Cripto',
    'fiatCurrencies': 'Moedas fiat',
    'cryptoAssets': 'Ativos cripto',
    'searchCurrenciesHint': 'Buscar moedas e cripto',
    'searchByHint': 'Busque por código, nome, símbolo ou apelido.',
    'searchAssetsHint': 'Buscar ativos',
    'searchFiatHint': 'Buscar moedas fiat',
    'noCurrencyMatches': 'Nenhuma moeda corresponde a “{query}”.',
    'addToFavorites': 'Adicionar aos favoritos',
    'removeFromFavorites': 'Remover dos favoritos',
    'onlyFavorites': 'Somente favoritos',
    'removeRow': 'Remover linha',
    'addRow': 'Adicionar linha',
    'clearRows': 'Limpar linhas',
    'clearRowsTitle': 'Limpar todas as linhas?',
    'clearRowsBody':
        'Os valores do cálculo serão limpos. O histórico não é afetado.',
    'calculatorTitle': 'Calcular',
    'calculatorSubtitle':
        'Cada linha é convertida para USD e depois somada em uma única moeda '
        'de saída.',
    'currenciesLabel': 'Moedas',
    'amountHint': 'Valor',
    'currency': 'Moeda',
    'outputCurrency': 'Moeda de saída',
    'outputLabel': 'Saída',
    'inputsLabel': 'Entradas',
    'selectCurrency': 'Selecionar moeda',
    'selectOutputCurrency': 'Selecionar moeda de saída',
    'result': 'Resultado',
    'resultEmpty': 'Digite um valor para começar.',
    'resultInvalid': 'Corrija a linha destacada.',
    'conversionNote':
        'Todas as linhas são convertidas para USD primeiro. Moedas diferentes '
        'nunca são somadas diretamente.',
    'usdReferenceNote': 'O USD é a referência única de cada taxa.',
    'saveToHistory': 'Salvar no histórico',
    'calculationSaved': 'Cálculo salvo no histórico.',
    'calculationSaveFailed': 'Não foi possível salvar o cálculo no histórico.',
    'nothingToSave': 'Digite um valor válido antes de salvar.',
    'invalidAmount': 'Digite um número válido.',
    'amountTooLarge': 'O valor é muito grande.',
    'resultTooLarge': 'O resultado é grande demais para calcular.',
    'errorNoRate': 'Não há taxa disponível para {code}.',
    'rowEquivalent': '≈ {amount} {code} equivalente',
    'rowOne': 'linha',
    'rowMany': 'linhas',
    'currencyOne': 'moeda',
    'currencyMany': 'moedas',
    'singleCurrency': 'Moeda única',
    'rowRateLabel': '1 {code} = {rate} {output}',
    'ratesTitle': 'Taxas',
    'fiatRates': 'Taxas fiat',
    'cryptoPrices': 'Preços cripto',
    'marketData': 'Dados de mercado',
    'exchangeRates': 'Taxas de câmbio',
    'ratesAndData': 'Taxas e dados',
    'refreshing': 'Atualizando…',
    'snapshotSaved': 'Último instantâneo: {time}. Em cache para uso offline.',
    'noRateSnapshot': 'Ainda não há instantâneo de taxas.',
    'rateSnapshot': 'Instantâneo de taxas',
    'ratesUnavailable':
        'As taxas estão indisponíveis. Taxas ausentes nunca são estimadas.',
    'ratesUpdateError': 'Não foi possível atualizar as taxas. Os dados existentes foram mantidos.',
    'cachedRatesLoadError': 'Não foi possível carregar as taxas em cache.',
    'preferencesLoadError': 'Não foi possível carregar as preferências locais.',
    'preferencesSaveError': 'Não foi possível salvar as preferências.',
    'favoritesLoadError': 'Não foi possível carregar os favoritos.',
    'favoritesSaveError': 'Não foi possível salvar os favoritos.',
    'historyLoadError': 'Não foi possível carregar o histórico.',
    'historySaveError': 'Não foi possível salvar o histórico.',
    'linkOpenFailed': 'Não foi possível abrir o link.',
    'favoritesTitle': 'Favoritos',
    'favoritesSubtitle':
        'Suas moedas e criptos usuais, com taxas e preços atuais.',
    'favoriteCurrencies': 'Ativos favoritos',
    'noFavoritesTitle': 'Ainda não há favoritos.',
    'noFavoritesBody':
        'Marque um ativo com a estrela em Mercados ou no seletor de moedas.',
    'noFavoriteCurrencies': 'Marque uma moeda no seletor para mantê-la aqui.',
    'browseMarkets': 'Explorar mercados',
    'addToCalculator': 'Adicionar ao cálculo',
    'addedCurrencyToCalculator': '{code} foi adicionado como linha do cálculo.',
    'outputCurrencyChanged': 'Moeda de saída definida como {code}.',
    'setAsOutput': 'Usar como saída',
    'noMarketQuote': 'Sem preço de mercado',
    'noRate': 'Sem taxa',
    'favoriteOne': 'favorito',
    'favoriteMany': 'favoritos',
    'favoritePricesNote':
        'As variações cripto são de 24 h; linhas fiat não mostram variação.',
    'historyTitle': 'Histórico',
    'historySubtitle': 'Cálculos salvos e o instantâneo de taxas que usaram.',
    'historyEmptyTitle': 'Ainda não há cálculos salvos.',
    'historyEmptyBody': 'Salve um resultado no cálculo e reabra aqui.',
    'goToCalculator': 'Ir para o cálculo',
    'clearHistory': 'Limpar histórico',
    'clearHistoryTitle': 'Limpar todo o histórico?',
    'clearHistoryBodyOne':
        '1 cálculo salvo será removido permanentemente deste dispositivo. '
        'Não é possível desfazer.',
    'clearHistoryBodyMany':
        '{count} cálculos salvos serão removidos permanentemente deste '
        'dispositivo. Não é possível desfazer.',
    'clearHistoryConfirm': 'Excluir tudo',
    'historyCleared': 'Histórico limpo.',
    'historyOne': 'cálculo',
    'historyMany': 'cálculos',
    'storedResult': 'Resultado salvo',
    'currentResult': 'Resultado atual',
    'storedResultNote': 'Calculado com as taxas salvas em {time}.',
    'currentResultNote': 'Recalculado com as taxas disponíveis agora.',
    'restoreToCalculator': 'Restaurar no cálculo',
    'restoredToCalculator': 'Cálculo restaurado.',
    'deleteEntry': 'Excluir registro',
    'entryDeleted': 'Registro excluído.',
    'savedWithLiveRates': 'Salvo com taxas ao vivo',
    'savedWithCachedRates': 'Salvo com taxas em cache',
    'savedWithUnavailableRates': 'Sem instantâneo de taxas',
    'calculationDetails': 'Detalhes do cálculo',
    'currentRatesUnavailable': 'Não é possível recalcular com as taxas atuais.',
    'historyRateSnapshotNote':
        'O resultado salvo não muda; o atual usa as taxas ao vivo.',
    'marketsTitle': 'Mercados',
    'marketsSubtitle':
        'Cripto, fiat, metais, ações e índices com fontes explícitas.',
    'cryptoMarkets': 'Cripto',
    'fiatMarkets': 'Fiat',
    'assetsTab': 'Ações e metais',
    'assetsLoaded': '{count} {word} carregados',
    'assetOne': 'ativo',
    'assetMany': 'ativos',
    'currenciesLoaded': '{count} {word}',
    'filter': 'Filtro',
    'filterAll': 'Tudo',
    'filterTop100': 'Top 100',
    'filterPopular': 'Populares',
    'filterGainers': 'Em alta',
    'filterLosers': 'Em baixa',
    'filterFavorites': 'Somente favoritos',
    'sortBy': 'Ordenar',
    'sortMarketCap': 'Valor de mercado',
    'sortPrice': 'Preço',
    'sortChange': 'Variação 24 h',
    'sortName': 'Nome',
    'sortRate': 'Taxa',
    'ascending': 'Crescente',
    'descending': 'Decrescente',
    'loadMore': 'Carregar mais',
    'loadingMore': 'Carregando mais…',
    'marketUnavailableTitle': 'Os dados de mercado estão indisponíveis.',
    'marketUnavailableBody': 'Não foi possível conectar e não há cache. Preços nunca são inventados.',
    'marketEmpty': 'O provedor não retornou preços utilizáveis.',
    'marketRefreshError':
        'A atualização do mercado falhou. Os preços atuais continuam visíveis.',
    'marketCachedNote': 'Mostrando preços em cache de {time}.',
    'marketPricesInOutput':
        'Os preços são mostrados na moeda de saída selecionada.',
    'marketPricesInUsd':
        'A taxa de saída não está disponível; os preços são mostrados em USD.',
    'marketDataDisclaimer':
        'Os dados de mercado são indicativos e não constituem aconselhamento '
        'financeiro.',
    'marketsDataBy': 'Dados por CoinGecko',
    'noMarketMatches': 'Nenhum ativo corresponde a estes filtros.',
    'noFavoriteAssets':
        'Ainda não há criptoativos favoritos. Marque um ativo com a estrela.',
    'searchLoadedOnly': 'A busca cobre os {count} ativos carregados. Carregue mais para ver o restante.',
    'referenceEquivalent': '1 {reference} = {amount} {code}',
    'inverseEquivalent': '1 {code} = {amount} {reference}',
    'filterNoResults': 'Nada corresponde a este filtro.',
    'marketCap': 'Valor de mercado',
    'volume24h': 'Volume 24 h',
    'change24h': '24 h',
    'high': 'Máxima',
    'low': 'Mínima',
    'periodChange': 'Variação do período',
    'chartTitle': 'Gráfico de preço de {name}',
    'chartLoading': 'Carregando gráfico…',
    'chartUnavailable':
        'Os dados do gráfico não estão disponíveis para este período.',
    'chartCachedNote': 'Mostrando um gráfico em cache.',
    'chartError': 'Não foi possível atualizar o gráfico.',
    'chartRetry': 'Tentar novamente o gráfico',
    'chartRange': 'Período',
    'chart24h': '24 h',
    'chart7d': '7 d',
    'chart30d': '30 d',
    'chartUsdNote': 'Os preços do gráfico são mostrados em USD do CoinGecko.',
    'viewChart': 'Ver gráfico',
    'referenceCurrency': 'Moeda de referência',
    'selectReference': 'Selecionar moeda de referência',
    'fiatReferenceNote': 'Os valores são mostrados por 1 {reference}.',
    'fiatRateListNote':
        'As taxas fiat são dados diários do provedor; não há variação de 24 h.',
    'noFiatRates': 'Não há taxas fiat para esta referência.',
    'fiatMarketStatus': 'Taxas fiat por ExchangeRate-API',
    'selectOutputOrRow':
        'Adicione como linha do cálculo ou use como moeda de saída.',
    'settingsTitle': 'Ajustes',
    'settingsSubtitle': 'Aparência, idioma, taxas, dados e atribuição.',
    'preferencesTitle': 'Preferências',
    'appearance': 'Aparência',
    'appearanceDescription':
        'O tema escuro é o padrão. O claro mantém a mesma paleta serena.',
    'themeDark': 'Escuro',
    'themeLight': 'Claro',
    'themeSystem': 'Sistema',
    'language': 'Idioma',
    'languageDescription':
        'A interface está disponível em oito idiomas. A busca também entende '
        'nomes localizados, códigos ISO, símbolos e apelidos.',
    'settingsOutputDescription':
        'Cada total é expresso nesta moeda. Os preços de mercado a seguem '
        'quando há taxa disponível.',
    'settingsRatesDescription':
        'Instantâneos ao vivo e em cache são rotulados separadamente. '
        'Atualizar muda fiat, cripto e mercados juntos.',
    'marketOverview': 'Visão do mercado',
    'storage': 'Armazenamento',
    'storageDescription':
        'Preferências, favoritos, conversões rápidas e histórico ficam neste '
        'dispositivo. Instantâneos são cacheados para uso offline.',
    'favoritesSavedOne': 'favorito salvo',
    'favoritesSavedMany': 'favoritos salvos',
    'historySavedOne': 'cálculo salvo',
    'historySavedMany': 'cálculos salvos',
    'attribution': 'Atribuição',
    'fiatDataBy': 'Dados fiat por',
    'cryptoDataBy': 'dados cripto por',
    'dataDescription':
        'As taxas são indicativas e não constituem aconselhamento financeiro. '
        'Os provedores são independentes; o Birimm não é afiliado a eles.',
    'about': 'Sobre o Birimm',
    'aboutBody':
        'Birimm é uma ferramenta tranquila que reduz cálculos com várias moedas '
        'a um total claro. Fiat, cripto, ações, metais e índices passam pela '
        'mesma referência USD; taxas ausentes nunca são inventadas.',
    'closeSettings': 'Fechar ajustes',
    'quickTitle': 'Conversão rápida',
    'quickSubtitle':
        'Um valor, dois ativos, uma resposta imediata. A calculadora avançada '
        'fica a um toque.',
    'quickTab': 'Rápida',
    'advancedTab': 'Avançada',
    'quickCardTitle': 'Converter',
    'quickAmountLabel': 'Valor',
    'quickFrom': 'De',
    'quickTo': 'Para',
    'quickSwap': 'Inverter moedas',
    'quickResultLabel': 'Valor convertido',
    'quickRateLine': '1 {from} = {rate} {to}',
    'quickParseLabel': 'Digite uma conversão',
    'quickParseHint': 'ex.: 100 USD to EUR',
    'quickParseExamples': 'Tente “5 manat kaç TL” ou “10 gram gold to AZN”.',
    'quickParseInvalid':
        'Não foi possível ler a conversão. Inclua um valor e dois ativos, por '
        'exemplo “100 USD to EUR”.',
    'quickParseAmbiguous':
        '“{tokens}” corresponde a mais de um ativo. Escolha nos seletores.',
    'quickRecent': 'Conversões recentes',
    'quickNoRecent': 'Suas conversões recentes aparecerão aqui.',
    'quickClearRecent': 'Limpar conversões recentes',
    'quickUseInCalculator': 'Usar na calculadora avançada',
    'quickGold': 'Ouro',
    'quickSilver': 'Prata',
    'quickMetals': 'Metais',
    'quickGram': 'grama',
    'quickPerGram': 'por grama',
    'quickNoRate':
        'Falta uma taxa para esta conversão. Nenhuma estimativa é mostrada.',
    'quickSelectPrompt': 'Escolha os ativos de origem e destino.',
    'quickEquivalent': 'Convertido pela referência USD.',
    'quickFavorites': 'Favoritos',
    'quickExampleOne': '5 AZN → TRY',
    'quickExampleTwo': '100 USD → EUR',
    'quickExampleThree': '10 g de ouro → AZN',
    'quickAddedToCalculator':
        'A conversão foi adicionada à calculadora avançada.',
    'copy': 'Copiar',
    'copyDone': 'Copiado.',
    'assetsTitle': 'Ações e metais',
    'assetsSubtitle':
        'Grandes ações internacionais, empresas do BIST, metais e índices.',
    'assetSearchHint': 'Buscar por nome, ticker, bolsa ou índice',
    'assetDelayNote':
        'As cotações podem estar atrasadas. O horário acompanha cada preço; '
        'nenhum valor é estimado.',
    'assetSourceBy': 'Cotações por Yahoo Finance',
    'assetUnavailableTitle': 'As cotações de ativos estão indisponíveis.',
    'assetUnavailableBody':
        'Não foi possível acessar o provedor e não há cache. Preços '
        'provisórios não são exibidos.',
    'assetCachedNote': 'Mostrando cotações em cache de {time}.',
    'assetRefreshError':
        'Não foi possível atualizar as cotações. As existentes foram mantidas.',
    'assetPrice': 'Preço',
    'assetChange': 'Variação',
    'assetPreviousClose': 'Fechamento anterior',
    'assetMarketTime': 'Horário da cotação',
    'assetExchange': 'Bolsa',
    'assetCurrency': 'Moeda da cotação',
    'assetUseInQuick': 'Converter na Rápida',
    'assetNoMatches': 'Nenhum ativo corresponde a esta busca.',
    'assetDataProviderNote':
        'Os dados de ativos são fornecidos pelo Yahoo Finance para uso pessoal '
        'e não comercial e podem estar atrasados. Confirme com sua corretora '
        'antes de agir.',
    'assetQuoteDelayed': 'Atrasado',
    'assetQuoteUnavailable': 'Sem cotação',
    'assetSectionMetals': 'Metais preciosos',
    'assetSectionIndices': 'Índices',
    'assetSectionStocks': 'Ações',
    'assetPerGram': 'por grama',
    'assetPerOunce': 'por onça troy',
    'assetRefresh': 'Atualizar cotações',
    'aboutDeveloper': 'Sobre e desenvolvedor',
    'developedBy': 'Desenvolvido por',
    'versionLabelShort': 'Versão',
    'buildLabel': 'Build',
    'website': 'Site',
    'repository': 'Repositório',
    'dataSources': 'Fontes de dados',
    'privacy': 'Privacidade',
    'privacyBody':
        'Sem contas, análise ou rastreamento. Preferências, favoritos, '
        'conversões rápidas e histórico ficam neste dispositivo.',
    'viewRepository': 'Abrir o repositório',
    'marketDataByYahoo': 'Dados de ativos por Yahoo Finance',
    'brandAssets': 'Marca e ícones',
    'searchTry': 'Tente outra grafia, código ISO, símbolo ou apelido.',
  },
};
