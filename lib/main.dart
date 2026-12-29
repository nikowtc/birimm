import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'models/listed_asset.dart';
import 'providers/asset_quotes_controller.dart';
import 'providers/calculator_controller.dart';
import 'providers/markets_controller.dart';
import 'services/app_storage.dart';
import 'services/asset_quote_service.dart';
import 'services/crypto_rate_service.dart';
import 'services/exchange_rate_repository.dart';
import 'services/fiat_rate_service.dart';
import 'services/market_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final storage = AppStorage(SharedPreferencesStore(preferences));
  final client = http.Client();
  final controller = CalculatorController(
    ratesRepository: ExchangeRateRepository(
      fiatService: OpenErApiFiatRateService(client: client),
      cryptoService: CoinGeckoCryptoRateService(client: client),
      storage: storage,
    ),
    storage: storage,
    autoRefreshInterval: const Duration(hours: 1),
  );
  final marketsController = MarketsController(
    service: CoinGeckoMarketDataService(client: client),
    storage: storage,
    autoRefreshInterval: const Duration(minutes: 15),
  );
  final assetQuotesController = AssetQuotesController(
    service: YahooFinanceAssetQuoteService(client: client),
    storage: storage,
    assets: AssetCatalog.byKind(ListedAssetKind.metal),
    autoRefreshInterval: const Duration(minutes: 15),
  );

  runApp(
    CurrencyCalculatorApp(
      controller: controller,
      marketsController: marketsController,
      assetQuotesController: assetQuotesController,
    ),
  );
}
