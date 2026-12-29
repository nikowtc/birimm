import 'currency.dart';
import 'currency_catalog.dart';

enum ListedAssetKind { metal, marketIndex, stock }

/// A curated, provider-backed asset identity.
///
/// The display symbol is separate from the provider symbol so a ticker can be
/// shown without exchange-specific suffixes while the request stays stable.
class ListedAsset {
  const ListedAsset({
    required this.symbol,
    required this.providerSymbol,
    required this.name,
    required this.exchange,
    required this.kind,
    this.currencyCode,
    this.aliases = const [],
    this.displayUnit,
  });

  final String symbol;
  final String providerSymbol;
  final String name;
  final String exchange;
  final ListedAssetKind kind;
  final String? currencyCode;
  final List<String> aliases;
  final String? displayUnit;

  bool get isMetal => kind == ListedAssetKind.metal;

  Currency? get quoteCurrency =>
      currencyCode == null ? null : CurrencyCatalog.fiatCurrency(currencyCode!);

  String get searchBlob => [
    symbol,
    providerSymbol,
    name,
    exchange,
    currencyCode ?? '',
    ...aliases,
  ].join(' ');
}

/// A validated quote from the asset provider.
///
/// [price] is the provider-native price. Metals are quoted per troy ounce by
/// the provider and converted to grams only for display and conversion; the
/// raw value is never invented or interpolated.
class AssetQuote {
  const AssetQuote({
    required this.asset,
    required this.price,
    required this.currency,
    required this.fetchedAt,
    this.previousClose,
    this.changePercent,
    this.marketTime,
  });

  static const double gramsPerTroyOunce = 31.1034768;

  final ListedAsset asset;
  final double price;
  final String currency;
  final DateTime fetchedAt;
  final double? previousClose;
  final double? changePercent;
  final DateTime? marketTime;

  String get code => asset.symbol;

  double get displayPrice => asset.isMetal ? price / gramsPerTroyOunce : price;

  String get displayUnit => asset.isMetal ? 'g' : '';

  double? get usdPerGram {
    if (!asset.isMetal || currency != 'USD') return null;
    final value = price / gramsPerTroyOunce;
    return value.isFinite && value > 0 ? value : null;
  }

  Map<String, Object?> toJson() => {
    'symbol': asset.symbol,
    'providerSymbol': asset.providerSymbol,
    'name': asset.name,
    'exchange': asset.exchange,
    'kind': asset.kind.name,
    'currencyCode': asset.currencyCode,
    'displayUnit': asset.displayUnit,
    'aliases': asset.aliases,
    'price': price,
    'currency': currency,
    'previousClose': previousClose,
    'changePercent': changePercent,
    'marketTime': marketTime?.toUtc().toIso8601String(),
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
  };

  static AssetQuote? fromJson(Object? value) {
    if (value is! Map) return null;
    final json = Map<String, Object?>.from(value);
    final symbol = json['symbol'];
    final providerSymbol = json['providerSymbol'];
    final name = json['name'];
    final exchange = json['exchange'];
    final kindName = json['kind'];
    final rawPrice = json['price'];
    final currency = json['currency'];
    final rawFetchedAt = json['fetchedAt'];
    final fetchedAt = rawFetchedAt is String
        ? DateTime.tryParse(rawFetchedAt)
        : null;
    if (symbol is! String ||
        providerSymbol is! String ||
        name is! String ||
        exchange is! String ||
        kindName is! String ||
        rawPrice is! num ||
        currency is! String ||
        fetchedAt == null) {
      return null;
    }
    ListedAssetKind? kind;
    // Legacy cache compatibility: older snapshots stored index quotes as "index";
    // the enum value was renamed to `marketIndex` because Dart 3 reserves
    // `Enum.index` as an instance getter.
    if (kindName == 'index') {
      kind = ListedAssetKind.marketIndex;
    } else {
      for (final candidate in ListedAssetKind.values) {
        if (candidate.name == kindName) {
          kind = candidate;
          break;
        }
      }
    }
    final price = rawPrice.toDouble();
    if (kind == null || !price.isFinite || price <= 0) return null;
    final rawAliases = json['aliases'];
    return AssetQuote(
      asset: ListedAsset(
        symbol: symbol,
        providerSymbol: providerSymbol,
        name: name,
        exchange: exchange,
        kind: kind,
        currencyCode: json['currencyCode'] is String
            ? json['currencyCode'] as String
            : null,
        displayUnit: json['displayUnit'] is String
            ? json['displayUnit'] as String
            : null,
        aliases: rawAliases is List
            ? rawAliases.whereType<String>().toList(growable: false)
            : const [],
      ),
      price: price,
      currency: currency,
      fetchedAt: fetchedAt.toUtc(),
      previousClose: _finite(json['previousClose']),
      changePercent: _finite(json['changePercent']),
      marketTime: json['marketTime'] is String
          ? DateTime.tryParse(json['marketTime'] as String)?.toUtc()
          : null,
    );
  }

  static double? _finite(Object? value) {
    if (value is! num) return null;
    final number = value.toDouble();
    return number.isFinite ? number : null;
  }
}

class AssetQuoteSnapshot {
  const AssetQuoteSnapshot({
    required this.quotes,
    required this.fetchedAt,
    this.failedSymbols = const [],
  });

  static const int cacheVersion = 1;

  final List<AssetQuote> quotes;
  final DateTime fetchedAt;
  final List<String> failedSymbols;

  Map<String, Object?> toJson() => {
    'version': cacheVersion,
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
    'failedSymbols': failedSymbols,
    'quotes': quotes.map((quote) => quote.toJson()).toList(),
  };

  static AssetQuoteSnapshot? fromJson(Object? value) {
    if (value is! Map) return null;
    final json = Map<String, Object?>.from(value);
    if (json['version'] != cacheVersion) return null;
    final rawFetchedAt = json['fetchedAt'];
    final fetchedAt = rawFetchedAt is String
        ? DateTime.tryParse(rawFetchedAt)
        : null;
    final rawQuotes = json['quotes'];
    if (fetchedAt == null || rawQuotes is! List) return null;
    final quotes = <AssetQuote>[];
    final seen = <String>{};
    for (final raw in rawQuotes) {
      final quote = AssetQuote.fromJson(raw);
      if (quote == null || !seen.add(quote.code)) continue;
      quotes.add(quote);
    }
    if (quotes.isEmpty) return null;
    final rawFailed = json['failedSymbols'];
    return AssetQuoteSnapshot(
      quotes: List.unmodifiable(quotes),
      fetchedAt: fetchedAt.toUtc(),
      failedSymbols: rawFailed is List
          ? rawFailed.whereType<String>().toList(growable: false)
          : const [],
    );
  }
}

/// Curated coverage that the quote provider can serve without scraping.
///
/// Every entry is a real provider symbol. Nothing here contains a price.
abstract final class AssetCatalog {
  static const List<ListedAsset> all = [
    // Precious metals — provider quotes are USD per troy ounce.
    ListedAsset(
      symbol: 'XAU',
      providerSymbol: 'GC=F',
      name: 'Gold',
      exchange: 'COMEX',
      kind: ListedAssetKind.metal,
      currencyCode: 'USD',
      displayUnit: 'g',
      aliases: ['altın', 'altin', 'золото', 'oro', 'or', '黄金', '金', 'ouro'],
    ),
    ListedAsset(
      symbol: 'XAG',
      providerSymbol: 'SI=F',
      name: 'Silver',
      exchange: 'COMEX',
      kind: ListedAssetKind.metal,
      currencyCode: 'USD',
      displayUnit: 'g',
      aliases: [
        'gümüş',
        'gumus',
        'серебро',
        'plata',
        'argent',
        '白银',
        '銀',
        'prata',
      ],
    ),

    // Indices.
    ListedAsset(
      symbol: 'SPX',
      providerSymbol: '^GSPC',
      name: 'S&P 500',
      exchange: 'NYSE',
      kind: ListedAssetKind.marketIndex,
      currencyCode: 'USD',
      aliases: [
        'sp500',
        's&p',
        'sp 500',
        'стандарт энд пурс',
        '标普500',
        'S&P500',
      ],
    ),
    ListedAsset(
      symbol: 'NDX',
      providerSymbol: '^NDX',
      name: 'NASDAQ 100',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.marketIndex,
      currencyCode: 'USD',
      aliases: ['nasdaq', 'nasdaq100', 'наздак', '纳斯达克100', 'ナスダック100'],
    ),
    ListedAsset(
      symbol: 'DJI',
      providerSymbol: '^DJI',
      name: 'Dow Jones Industrial Average',
      exchange: 'NYSE',
      kind: ListedAssetKind.marketIndex,
      currencyCode: 'USD',
      aliases: ['dow', 'dow jones', 'доу джонс', '道琼斯', 'ダウ'],
    ),
    ListedAsset(
      symbol: 'XU100',
      providerSymbol: 'XU100.IS',
      name: 'BIST 100',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.marketIndex,
      currencyCode: 'TRY',
      aliases: ['bist', 'bist100', 'borsa istanbul', 'бист 100', '伊斯坦布尔100'],
    ),
    ListedAsset(
      symbol: 'DAX',
      providerSymbol: '^GDAXI',
      name: 'DAX 40',
      exchange: 'XETRA',
      kind: ListedAssetKind.marketIndex,
      currencyCode: 'EUR',
      aliases: ['dax40', 'дакс', '德国dax'],
    ),

    // International stocks.
    ListedAsset(
      symbol: 'AAPL',
      providerSymbol: 'AAPL',
      name: 'Apple Inc.',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['apple', 'эпл', '苹果', 'アップル'],
    ),
    ListedAsset(
      symbol: 'MSFT',
      providerSymbol: 'MSFT',
      name: 'Microsoft Corporation',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['microsoft', '微软', 'マイクロソフト'],
    ),
    ListedAsset(
      symbol: 'NVDA',
      providerSymbol: 'NVDA',
      name: 'NVIDIA Corporation',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['nvidia', 'нвидиа', '英伟达', 'エヌビディア'],
    ),
    ListedAsset(
      symbol: 'AMZN',
      providerSymbol: 'AMZN',
      name: 'Amazon.com, Inc.',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['amazon', '亚马逊', 'アマゾン'],
    ),
    ListedAsset(
      symbol: 'GOOGL',
      providerSymbol: 'GOOGL',
      name: 'Alphabet Inc.',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['google', 'alphabet', 'гугл', '谷歌', 'グーグル'],
    ),
    ListedAsset(
      symbol: 'TSLA',
      providerSymbol: 'TSLA',
      name: 'Tesla, Inc.',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['tesla', 'тесла', '特斯拉', 'テスラ'],
    ),
    ListedAsset(
      symbol: 'META',
      providerSymbol: 'META',
      name: 'Meta Platforms, Inc.',
      exchange: 'NASDAQ',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['facebook', 'мета', '脸书', 'メタ'],
    ),
    ListedAsset(
      symbol: 'JPM',
      providerSymbol: 'JPM',
      name: 'JPMorgan Chase & Co.',
      exchange: 'NYSE',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['jpmorgan', 'jp morgan', 'джпморган', '摩根大通'],
    ),
    ListedAsset(
      symbol: 'V',
      providerSymbol: 'V',
      name: 'Visa Inc.',
      exchange: 'NYSE',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['visa', 'виза', '维萨'],
    ),
    ListedAsset(
      symbol: 'XOM',
      providerSymbol: 'XOM',
      name: 'Exxon Mobil Corporation',
      exchange: 'NYSE',
      kind: ListedAssetKind.stock,
      currencyCode: 'USD',
      aliases: ['exxon', 'эксон', '埃克森美孚'],
    ),

    // Borsa İstanbul stocks.
    ListedAsset(
      symbol: 'THYAO',
      providerSymbol: 'THYAO.IS',
      name: 'Türk Hava Yolları',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['turkish airlines', 'thy', 'тюрк хава йоллары', '土耳其航空'],
    ),
    ListedAsset(
      symbol: 'ASELS',
      providerSymbol: 'ASELS.IS',
      name: 'Aselsan',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['aselsan', 'асэлсан'],
    ),
    ListedAsset(
      symbol: 'KCHOL',
      providerSymbol: 'KCHOL.IS',
      name: 'Koç Holding',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['koc holding', 'коч холдинг'],
    ),
    ListedAsset(
      symbol: 'BIMAS',
      providerSymbol: 'BIMAS.IS',
      name: 'BİM Birleşik Mağazalar',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['bim', 'бим'],
    ),
    ListedAsset(
      symbol: 'TUPRS',
      providerSymbol: 'TUPRS.IS',
      name: 'Tüpraş',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['tupras', 'тюпраш'],
    ),
    ListedAsset(
      symbol: 'GARAN',
      providerSymbol: 'GARAN.IS',
      name: 'Garanti BBVA',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['garanti', 'гаранти'],
    ),
    ListedAsset(
      symbol: 'SISE',
      providerSymbol: 'SISE.IS',
      name: 'Şişecam',
      exchange: 'Borsa İstanbul',
      kind: ListedAssetKind.stock,
      currencyCode: 'TRY',
      aliases: ['sisecam', 'шишеджам'],
    ),
  ];

  static ListedAsset? byCode(String? code) {
    if (code == null) return null;
    final normalized = code.trim().toUpperCase();
    for (final asset in all) {
      if (asset.symbol == normalized) return asset;
    }
    return null;
  }

  static List<ListedAsset> byKind(ListedAssetKind kind) =>
      all.where((asset) => asset.kind == kind).toList(growable: false);
}
