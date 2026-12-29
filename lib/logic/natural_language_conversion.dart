import '../models/currency.dart';
import '../utils/asset_search.dart';

enum ConversionParseFailure {
  empty,
  missingAmount,
  missingAssets,
  ambiguousSource,
  ambiguousTarget,
  unknownSource,
  unknownTarget,
}

class ConversionParseResult {
  const ConversionParseResult.parsed({
    required this.amount,
    required this.fromCode,
    required this.toCode,
    this.metalUnitGrams,
  }) : failure = null,
       sourceCandidates = const [],
       targetCandidates = const [];

  const ConversionParseResult.failed(
    this.failure, {
    this.sourceCandidates = const [],
    this.targetCandidates = const [],
  }) : amount = null,
       fromCode = null,
       toCode = null,
       metalUnitGrams = null;

  final ConversionParseFailure? failure;
  final double? amount;
  final String? fromCode;
  final String? toCode;

  /// For metal sources, the parsed amount is normalized to grams.
  final double? metalUnitGrams;
  final List<Currency> sourceCandidates;
  final List<Currency> targetCandidates;

  bool get isSuccess => failure == null && amount != null;
}

/// Deterministic natural-language conversion parsing.
///
/// No network or AI is involved. Ambiguous tokens return candidates instead of
/// silently choosing one, which keeps the no-guess rule for financial values.
class NaturalLanguageConversionParser {
  static const double gramsPerTroyOunce = 31.1034768;

  static const List<String> _connectors = [
    'kaç',
    'kac',
    'into',
    'to',
    'in',
    'en',
    'vers',
    'zu',
    'para',
    'на',
    'в',
    'à',
    'a',
    '等',
    '换',
    'から',
    'へ',
    'に',
    '에서',
    '로',
  ];

  static const List<String> _unitWords = [
    'troy ounces',
    'troy ounce',
    'grams',
    'grammes',
    'gramme',
    'gram',
    'gramm',
    'граммов',
    'грамма',
    'грамм',
    'gramos',
    'gramo',
    'gramas',
    'grama',
    'унций',
    'унции',
    'унция',
    'ounces',
    'ounce',
    'onzas',
    'onza',
    'onces',
    'once',
    'ons',
    '克',
    'グラム',
    '온스',
    'oz',
    'gr',
    'g',
  ];

  ConversionParseResult parse(
    String input, {
    required List<Currency> currencies,
    String languageCode = 'en',
  }) {
    var text = input.trim();
    if (text.isEmpty) {
      return const ConversionParseResult.failed(ConversionParseFailure.empty);
    }
    text = text.replaceAll('→', ' to ').replaceAll('->', ' to ');
    text = text.replaceAll('=', ' to ');

    final amountMatch = RegExp(r'^[+-]?(?:\d+(?:[.,\s]\d+)*|[.,]\d+)')
        .firstMatch(text);
    if (amountMatch == null) {
      return const ConversionParseResult.failed(
        ConversionParseFailure.missingAmount,
      );
    }
    final amount = _parseNumber(amountMatch.group(0)!);
    if (amount == null || !amount.isFinite) {
      return const ConversionParseResult.failed(
        ConversionParseFailure.missingAmount,
      );
    }
    var rest = text.substring(amountMatch.end).trim();
    if (rest.isEmpty) {
      return const ConversionParseResult.failed(
        ConversionParseFailure.missingAssets,
      );
    }

    var multiplier = 1.0;
    final lower = rest.toLowerCase();
    for (final unit in _unitWords) {
      if (lower == unit) {
        rest = '';
        break;
      }
      if (lower.startsWith('$unit ')) {
        rest = rest.substring(unit.length).trim();
        multiplier = _unitMultiplier(unit);
        break;
      }
    }
    if (rest.isEmpty) {
      return const ConversionParseResult.failed(
        ConversionParseFailure.missingAssets,
      );
    }

    final split = _splitAssets(rest, currencies, languageCode);
    if (split == null) {
      return const ConversionParseResult.failed(
        ConversionParseFailure.missingAssets,
      );
    }
    final (sourceToken, targetToken) = split;

    final sources = resolveCurrencyToken(
      sourceToken,
      currencies,
      languageCode: languageCode,
    );
    if (sources.isEmpty) {
      return ConversionParseResult.failed(ConversionParseFailure.unknownSource);
    }
    if (sources.length > 1 && !_singleExact(sourceToken, sources)) {
      return ConversionParseResult.failed(
        ConversionParseFailure.ambiguousSource,
        sourceCandidates: sources,
      );
    }
    final targets = resolveCurrencyToken(
      targetToken,
      currencies,
      languageCode: languageCode,
    );
    if (targets.isEmpty) {
      return ConversionParseResult.failed(ConversionParseFailure.unknownTarget);
    }
    if (targets.length > 1 && !_singleExact(targetToken, targets)) {
      return ConversionParseResult.failed(
        ConversionParseFailure.ambiguousTarget,
        targetCandidates: targets,
      );
    }

    final source = sources.first;
    final target = targets.first;
    final isMetalSource = source.code == 'XAU' || source.code == 'XAG';
    final normalizedAmount = isMetalSource ? amount * multiplier : amount;
    return ConversionParseResult.parsed(
      amount: normalizedAmount,
      fromCode: source.code,
      toCode: target.code,
      metalUnitGrams: isMetalSource ? normalizedAmount : null,
    );
  }

  (String, String)? _splitAssets(
    String rest,
    List<Currency> currencies,
    String languageCode,
  ) {
    final lower = rest.toLowerCase();
    // Keyword connectors first, longest first to prefer "kaç" over "a".
    final ordered = [..._connectors]
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final connector in ordered) {
      final pattern = RegExp(
        '(^|\\s)${RegExp.escape(connector)}(\\s|\$)',
        caseSensitive: false,
      );
      final match = pattern.firstMatch(lower);
      if (match == null) continue;
      final left = rest.substring(0, match.start).trim();
      var right = rest.substring(match.end).trim();
      // Japanese particles can trail the target ("TL に").
      right = right.replaceAll(RegExp(r'\s*(に|へ|로|에서)\s*$'), '').trim();
      if (left.isNotEmpty && right.isNotEmpty) {
        return (left, right);
      }
    }

    // No explicit connector: try every token split and keep the first where
    // both sides resolve uniquely.
    final tokens = rest.split(RegExp(r'\s+'));
    for (var index = 1; index < tokens.length; index++) {
      final left = tokens.sublist(0, index).join(' ');
      final right = tokens.sublist(index).join(' ');
      final leftMatches = resolveCurrencyToken(
        left,
        currencies,
        languageCode: languageCode,
      );
      final rightMatches = resolveCurrencyToken(
        right,
        currencies,
        languageCode: languageCode,
      );
      if (leftMatches.length == 1 && rightMatches.length == 1) {
        return (left, right);
      }
    }
    return null;
  }

  bool _singleExact(String token, List<Currency> matches) {
    final normalized = normalizeSearch(token);
    var exactCount = 0;
    for (final currency in matches) {
      for (final term in [currency.code, currency.symbol]) {
        if (normalizeSearch(term) == normalized) exactCount++;
      }
    }
    return exactCount == 1;
  }

  double _unitMultiplier(String unit) {
    return switch (unit) {
      'ounce' ||
      'ounces' ||
      'oz' ||
      'onzas' ||
      'onza' ||
      'onces' ||
      'once' ||
      'унций' ||
      'унции' ||
      'унция' ||
      '온스' => gramsPerTroyOunce,
      _ => 1,
    };
  }

  double? _parseNumber(String raw) {
    var value = raw.replaceAll(RegExp(r'\s'), '').replaceAll('\u00a0', '');
    if (value.contains(',') && value.contains('.')) {
      final lastComma = value.lastIndexOf(',');
      final lastDot = value.lastIndexOf('.');
      if (lastComma > lastDot) {
        value = value.replaceAll('.', '').replaceAll(',', '.');
      } else {
        value = value.replaceAll(',', '');
      }
    } else if (value.contains(',')) {
      final parts = value.split(',');
      if (parts.length == 2 && parts[1].length != 3) {
        value = value.replaceAll(',', '.');
      } else {
        value = value.replaceAll(',', '');
      }
    }
    return double.tryParse(value);
  }
}
