import 'currency.dart';

class _FiatMeta {
  const _FiatMeta(this.name, this.symbol);

  final String name;
  final String symbol;
}

/// Static display metadata plus the CoinGecko identifiers used by the app.
///
/// Exchange rates themselves are never defined here. Only names, symbols and
/// asset identifiers live in this catalog.
abstract final class CurrencyCatalog {
  static const List<Currency> cryptoCurrencies = [
    Currency(
      code: 'BTC',
      name: 'Bitcoin',
      symbol: '₿',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'bitcoin',
    ),
    Currency(
      code: 'ETH',
      name: 'Ethereum',
      symbol: 'Ξ',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'ethereum',
    ),
    Currency(
      code: 'BNB',
      name: 'BNB',
      symbol: 'BNB',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'binancecoin',
    ),
    Currency(
      code: 'SOL',
      name: 'Solana',
      symbol: 'SOL',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'solana',
    ),
    Currency(
      code: 'XRP',
      name: 'XRP',
      symbol: 'XRP',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'ripple',
    ),
    Currency(
      code: 'ADA',
      name: 'Cardano',
      symbol: 'ADA',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'cardano',
    ),
    Currency(
      code: 'DOGE',
      name: 'Dogecoin',
      symbol: 'Ð',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'dogecoin',
    ),
    Currency(
      code: 'TRX',
      name: 'TRON',
      symbol: 'TRX',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'tron',
    ),
    Currency(
      code: 'USDT',
      name: 'Tether',
      symbol: '₮',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'tether',
    ),
    Currency(
      code: 'USDC',
      name: 'USD Coin',
      symbol: r'$',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'usd-coin',
    ),
    Currency(
      code: 'LINK',
      name: 'Chainlink',
      symbol: 'LINK',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'chainlink',
    ),
    Currency(
      code: 'AVAX',
      name: 'Avalanche',
      symbol: 'AVAX',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'avalanche-2',
    ),
    Currency(
      code: 'DOT',
      name: 'Polkadot',
      symbol: 'DOT',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'polkadot',
    ),
    Currency(
      code: 'LTC',
      name: 'Litecoin',
      symbol: 'Ł',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'litecoin',
    ),
    Currency(
      code: 'BCH',
      name: 'Bitcoin Cash',
      symbol: 'BCH',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'bitcoin-cash',
    ),
    Currency(
      code: 'XLM',
      name: 'Stellar',
      symbol: 'XLM',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'stellar',
    ),
    Currency(
      code: 'TON',
      name: 'Toncoin',
      symbol: 'TON',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'the-open-network',
    ),
    Currency(
      code: 'SHIB',
      name: 'Shiba Inu',
      symbol: 'SHIB',
      kind: CurrencyKind.crypto,
      coinGeckoId: 'shiba-inu',
    ),
  ];

  static const List<Currency> metals = [
    Currency(code: 'XAU', name: 'Gold', symbol: 'g', kind: CurrencyKind.metal),
    Currency(
      code: 'XAG',
      name: 'Silver',
      symbol: 'g',
      kind: CurrencyKind.metal,
    ),
  ];

  static const Map<String, _FiatMeta> _fiatMeta = {
    'USD': _FiatMeta('United States Dollar', r'$'),
    'EUR': _FiatMeta('Euro', '€'),
    'GBP': _FiatMeta('British Pound', '£'),
    'TRY': _FiatMeta('Turkish Lira', '₺'),
    'AZN': _FiatMeta('Azerbaijani Manat', '₼'),
    'JPY': _FiatMeta('Japanese Yen', '¥'),
    'CHF': _FiatMeta('Swiss Franc', 'CHF'),
    'CAD': _FiatMeta('Canadian Dollar', r'C$'),
    'AUD': _FiatMeta('Australian Dollar', r'A$'),
    'CNY': _FiatMeta('Chinese Yuan', '¥'),
    'CNH': _FiatMeta('Offshore Chinese Yuan', '¥'),
    'INR': _FiatMeta('Indian Rupee', '₹'),
    'RUB': _FiatMeta('Russian Ruble', '₽'),
    'AED': _FiatMeta('UAE Dirham', 'د.إ'),
    'SAR': _FiatMeta('Saudi Riyal', '﷼'),
    'QAR': _FiatMeta('Qatari Riyal', '﷼'),
    'KWD': _FiatMeta('Kuwaiti Dinar', 'د.ك'),
    'BHD': _FiatMeta('Bahraini Dinar', 'د.ب'),
    'OMR': _FiatMeta('Omani Rial', '﷼'),
    'JOD': _FiatMeta('Jordanian Dinar', 'د.ا'),
    'KZT': _FiatMeta('Kazakhstani Tenge', '₸'),
    'GEL': _FiatMeta('Georgian Lari', '₾'),
    'UAH': _FiatMeta('Ukrainian Hryvnia', '₴'),
    'PLN': _FiatMeta('Polish Zloty', 'zł'),
    'SEK': _FiatMeta('Swedish Krona', 'kr'),
    'NOK': _FiatMeta('Norwegian Krone', 'kr'),
    'DKK': _FiatMeta('Danish Krone', 'kr'),
    'ISK': _FiatMeta('Icelandic Krona', 'kr'),
    'CZK': _FiatMeta('Czech Koruna', 'Kč'),
    'HUF': _FiatMeta('Hungarian Forint', 'Ft'),
    'RON': _FiatMeta('Romanian Leu', 'lei'),
    'BGN': _FiatMeta('Bulgarian Lev', 'лв'),
    'RSD': _FiatMeta('Serbian Dinar', 'дин'),
    'MXN': _FiatMeta('Mexican Peso', r'$'),
    'BRL': _FiatMeta('Brazilian Real', r'R$'),
    'ZAR': _FiatMeta('South African Rand', 'R'),
    'KRW': _FiatMeta('South Korean Won', '₩'),
    'SGD': _FiatMeta('Singapore Dollar', r'S$'),
    'HKD': _FiatMeta('Hong Kong Dollar', r'HK$'),
    'NZD': _FiatMeta('New Zealand Dollar', r'NZ$'),
    'THB': _FiatMeta('Thai Baht', '฿'),
    'IDR': _FiatMeta('Indonesian Rupiah', 'Rp'),
    'MYR': _FiatMeta('Malaysian Ringgit', 'RM'),
    'PHP': _FiatMeta('Philippine Peso', '₱'),
    'VND': _FiatMeta('Vietnamese Dong', '₫'),
    'EGP': _FiatMeta('Egyptian Pound', 'E£'),
    'ILS': _FiatMeta('Israeli New Shekel', '₪'),
    'PKR': _FiatMeta('Pakistani Rupee', '₨'),
    'BDT': _FiatMeta('Bangladeshi Taka', '৳'),
    'LKR': _FiatMeta('Sri Lankan Rupee', 'Rs'),
    'NPR': _FiatMeta('Nepalese Rupee', 'Rs'),
    'ARS': _FiatMeta('Argentine Peso', r'$'),
    'CLP': _FiatMeta('Chilean Peso', r'$'),
    'COP': _FiatMeta('Colombian Peso', r'$'),
    'PEN': _FiatMeta('Peruvian Sol', 'S/'),
    'UYU': _FiatMeta('Uruguayan Peso', r'$U'),
    'DOP': _FiatMeta('Dominican Peso', r'RD$'),
    'TWD': _FiatMeta('New Taiwan Dollar', r'NT$'),
    'MAD': _FiatMeta('Moroccan Dirham', 'د.م.'),
    'TND': _FiatMeta('Tunisian Dinar', 'د.ت'),
    'NGN': _FiatMeta('Nigerian Naira', '₦'),
    'KES': _FiatMeta('Kenyan Shilling', 'KSh'),
    'GHS': _FiatMeta('Ghanaian Cedi', '₵'),
    'AFN': _FiatMeta('Afghan Afghani', '؋'),
    'AMD': _FiatMeta('Armenian Dram', '֏'),
    'BAM': _FiatMeta('Bosnian Convertible Mark', 'KM'),
    'BYN': _FiatMeta('Belarusian Ruble', 'Br'),
    'CRC': _FiatMeta('Costa Rican Colón', '₡'),
    'DZD': _FiatMeta('Algerian Dinar', 'د.ج'),
    'ETB': _FiatMeta('Ethiopian Birr', 'Br'),
    'GNF': _FiatMeta('Guinean Franc', 'FG'),
    'GTQ': _FiatMeta('Guatemalan Quetzal', 'Q'),
    'HNL': _FiatMeta('Honduran Lempira', 'L'),
    'JMD': _FiatMeta('Jamaican Dollar', r'$'),
    'KGS': _FiatMeta('Kyrgyzstani Som', 'с'),
    'KHR': _FiatMeta('Cambodian Riel', '៛'),
    'MNT': _FiatMeta('Mongolian Tugrik', '₮'),
    'MUR': _FiatMeta('Mauritian Rupee', '₨'),
    'MZN': _FiatMeta('Mozambican Metical', 'MT'),
    'NAD': _FiatMeta('Namibian Dollar', r'$'),
    'NIO': _FiatMeta('Nicaraguan Córdoba', r'C$'),
    'PAB': _FiatMeta('Panamanian Balboa', 'B/.'),
    'PYG': _FiatMeta('Paraguayan Guarani', '₲'),
    'RWF': _FiatMeta('Rwandan Franc', 'FRw'),
    'SDG': _FiatMeta('Sudanese Pound', 'ج.س.'),
    'SOS': _FiatMeta('Somali Shilling', 'Sh'),
    'SYP': _FiatMeta('Syrian Pound', '£'),
    'TJS': _FiatMeta('Tajikistani Somoni', 'SM'),
    'TZS': _FiatMeta('Tanzanian Shilling', 'TSh'),
    'UGX': _FiatMeta('Ugandan Shilling', 'USh'),
    'UZS': _FiatMeta('Uzbekistani Som', "so'm"),
    'VES': _FiatMeta('Venezuelan Bolívar', 'Bs.'),
    'XAF': _FiatMeta('Central African CFA Franc', 'FCFA'),
    'XOF': _FiatMeta('West African CFA Franc', 'CFA'),
    'XPF': _FiatMeta('CFP Franc', '₣'),
    'YER': _FiatMeta('Yemeni Rial', '﷼'),
    'ZMW': _FiatMeta('Zambian Kwacha', 'ZK'),
  };

  static const Map<String, int> _fiatRank = {
    'USD': 0,
    'EUR': 1,
    'GBP': 2,
    'TRY': 3,
    'AZN': 4,
    'JPY': 5,
    'CHF': 6,
    'CAD': 7,
    'AUD': 8,
    'CNY': 9,
    'INR': 10,
    'AED': 11,
    'KZT': 12,
    'GEL': 13,
    'UAH': 14,
    'RUB': 15,
  };

  static final Set<String> _baseFiatCodes = _fiatMeta.keys.toSet();

  /// Returns the complete selectable catalog.
  ///
  /// Fiat codes returned by the rate API are added even when they do not have
  /// curated display metadata. A missing name/symbol therefore never makes a
  /// rate impossible to select.
  static List<Currency> build({Iterable<String> fiatCodes = const []}) {
    final codes = <String>{
      ..._baseFiatCodes,
      ...fiatCodes
          .map((code) => code.trim().toUpperCase())
          .where((code) => code.isNotEmpty),
    };
    final currencies = <Currency>[
      for (final code in codes) fiatCurrency(code),
      ...cryptoCurrencies,
    ];
    currencies.sort(_compare);
    return List<Currency>.unmodifiable(currencies);
  }

  static Currency fiatCurrency(String code) {
    final normalized = code.trim().toUpperCase();
    final meta = _fiatMeta[normalized];
    return Currency(
      code: normalized,
      name: meta?.name ?? normalized,
      symbol: meta?.symbol ?? normalized,
      kind: CurrencyKind.fiat,
    );
  }

  static Currency? byCode(String? code) {
    if (code == null) return null;
    final normalized = code.trim().toUpperCase();
    for (final crypto in cryptoCurrencies) {
      if (crypto.code == normalized) return crypto;
    }
    for (final metal in metals) {
      if (metal.code == normalized) return metal;
    }
    if (_fiatMeta.containsKey(normalized) || _looksLikeFiatCode(normalized)) {
      return fiatCurrency(normalized);
    }
    return null;
  }

  static Currency? byCoinGeckoId(String? id) {
    if (id == null) return null;
    final normalized = id.trim();
    for (final crypto in cryptoCurrencies) {
      if (crypto.coinGeckoId == normalized) return crypto;
    }
    return null;
  }

  static bool _looksLikeFiatCode(String code) =>
      RegExp(r'^[A-Z]{2,8}$').hasMatch(code);

  static int _compare(Currency a, Currency b) {
    if (a.kind != b.kind) {
      return a.kind == CurrencyKind.fiat ? -1 : 1;
    }
    if (a.isFiat) {
      final aRank = _fiatRank[a.code] ?? 1000;
      final bRank = _fiatRank[b.code] ?? 1000;
      if (aRank != bRank) return aRank.compareTo(bRank);
    }
    return a.code.compareTo(b.code);
  }
}
