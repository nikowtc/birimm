import '../models/currency.dart';
import '../models/currency_names.dart';

/// One shared, forgiving search layer for every asset surface.
///
/// Matching folds case, diacritics, and common Turkish/Azeri letters, then
/// ranks exact code/symbol matches ahead of names, aliases, prefixes, and
/// substrings. The same function powers the currency picker, Markets search,
/// and the natural-language conversion parser.
String normalizeSearch(String input) {
  var value = input.toLowerCase().trim();
  const replacements = {
    'ı': 'i',
    '̇': '',
    'ş': 's',
    'ğ': 'g',
    'ç': 'c',
    'ö': 'o',
    'ü': 'u',
    'ñ': 'n',
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'å': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ý': 'y',
    'ł': 'l',
    'đ': 'd',
    'ø': 'o',
    'æ': 'ae',
    'ß': 'ss',
    'œ': 'oe',
  };
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(replacements[char] ?? char);
  }
  value = buffer.toString();
  // Strip any remaining combining marks (decomposed accents).
  value = value.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
  value = value.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ');
  return value.trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// A lower score is a better match. Returns null when nothing matches.
int? currencyMatchRank(Currency currency, String normalizedQuery) {
  if (normalizedQuery.isEmpty) return 99;
  final code = normalizeSearch(currency.code);
  final symbol = normalizeSearch(currency.symbol);
  if (code == normalizedQuery || symbol == normalizedQuery) return 0;
  if (code.startsWith(normalizedQuery)) return 1;

  var best = 99;
  for (final term in CurrencyNames.searchTerms(currency)) {
    final normalized = normalizeSearch(term);
    if (normalized.isEmpty) continue;
    if (normalized == normalizedQuery) {
      if (best > 2) best = 2;
    } else if (normalized.startsWith(normalizedQuery)) {
      if (best > 3) best = 3;
    } else if (normalized.contains(normalizedQuery)) {
      if (best > 4) best = 4;
    }
  }
  return best == 99 ? null : best;
}

/// Ranked, stable search over a currency list.
List<Currency> searchCurrencies(
  List<Currency> currencies,
  String query, {
  String languageCode = 'en',
}) {
  final normalized = normalizeSearch(query);
  if (normalized.isEmpty) return List<Currency>.unmodifiable(currencies);

  final ranked = <(int, int, Currency)>[];
  for (var index = 0; index < currencies.length; index++) {
    final currency = currencies[index];
    final rank = currencyMatchRank(currency, normalized);
    if (rank == null) continue;
    ranked.add((rank, index, currency));
  }
  ranked.sort((a, b) {
    final rank = a.$1.compareTo(b.$1);
    if (rank != 0) return rank;
    return a.$2.compareTo(b.$2);
  });
  return List<Currency>.unmodifiable(ranked.map((entry) => entry.$3));
}

/// Resolves one natural-language token (for example `manat`, `TL`, `₺`).
///
/// Exact matches win outright so `dollar` resolves to USD instead of matching
/// every dollar-named currency. When several assets match equally, all are
/// returned and the caller must ask the user rather than pick silently.
List<Currency> resolveCurrencyToken(
  String token,
  List<Currency> currencies, {
  String languageCode = 'en',
}) {
  final normalized = normalizeSearch(token);
  if (normalized.isEmpty) return const [];

  final exact = <Currency>[];
  final prefix = <Currency>[];
  final contains = <Currency>[];
  for (final currency in currencies) {
    final code = normalizeSearch(currency.code);
    final symbol = normalizeSearch(currency.symbol);
    var best = 99;
    if (code == normalized || symbol == normalized) {
      best = 0;
    } else {
      for (final term in CurrencyNames.searchTerms(currency)) {
        final candidate = normalizeSearch(term);
        if (candidate == normalized) {
          if (best > 1) best = 1;
        } else if (candidate.startsWith(normalized)) {
          if (best > 2) best = 2;
        } else if (normalized.length >= 3 && candidate.contains(normalized)) {
          if (best > 3) best = 3;
        }
      }
    }
    if (best == 0) {
      exact.insert(0, currency);
    } else if (best == 1) {
      exact.add(currency);
    } else if (best == 2) {
      prefix.add(currency);
    } else if (best == 3) {
      contains.add(currency);
    }
  }

  final result = exact.isNotEmpty
      ? exact
      : prefix.isNotEmpty
      ? prefix
      : contains;
  final seen = <String>{};
  return List<Currency>.unmodifiable(
    result.where((currency) => seen.add(currency.code)),
  );
}
