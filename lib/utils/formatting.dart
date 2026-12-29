import 'package:intl/intl.dart';

import '../models/currency.dart';

String formatAmount(
  double value,
  Currency currency, {
  String localeName = 'en_US',
}) {
  if (!value.isFinite) return '—';
  final normalized = value == 0 ? 0.0 : value;
  final absolute = normalized.abs();

  if (absolute > 0 && absolute < 0.00000001) {
    return normalized.toStringAsExponential(4);
  }

  final decimals = _decimalsFor(currency, absolute);
  final formatter = NumberFormat.decimalPatternDigits(
    locale: localeName,
    decimalDigits: decimals,
  );
  final formatted = formatter.format(normalized);
  if (!currency.isCrypto && !currency.isMetal && absolute >= 0.01) {
    return formatted;
  }
  return _trimTrailingZeros(
    formatted,
    minimumDecimals: 2,
    separator: _decimalSeparator(localeName),
  );
}

String formatRatio(double value, {String localeName = 'en_US'}) {
  if (!value.isFinite) return '—';
  final normalized = value == 0 ? 0.0 : value;
  final absolute = normalized.abs();
  if (absolute > 0 && absolute < 0.00000001) {
    return normalized.toStringAsExponential(4);
  }
  final decimals = absolute >= 100
      ? 2
      : absolute >= 1
      ? 4
      : absolute >= 0.01
      ? 6
      : 8;
  final formatted = NumberFormat.decimalPatternDigits(
    locale: localeName,
    decimalDigits: decimals,
  ).format(normalized);
  return _trimTrailingZeros(
    formatted,
    minimumDecimals: 2,
    separator: _decimalSeparator(localeName),
  );
}

String formatUnitRate(double value, {String localeName = 'en_US'}) {
  if (!value.isFinite) return '—';
  final absolute = value.abs();
  if (absolute > 0 && absolute < 0.00000001) {
    return value.toStringAsExponential(4);
  }
  final decimals = absolute >= 1000
      ? 2
      : absolute >= 1
      ? 4
      : absolute >= 0.01
      ? 6
      : 8;
  final formatted = NumberFormat.decimalPatternDigits(
    locale: localeName,
    decimalDigits: decimals,
  ).format(value);
  return _trimTrailingZeros(
    formatted,
    minimumDecimals: 2,
    separator: _decimalSeparator(localeName),
  );
}

String formatPercent(double value, {String localeName = 'en_US'}) {
  if (!value.isFinite) return '—';
  final formatted = NumberFormat.decimalPatternDigits(
    locale: localeName,
    decimalDigits: 2,
  ).format(value);
  final sign = value > 0 ? '+' : '';
  return '$sign$formatted%';
}

String formatCompact(double value, {String localeName = 'en_US'}) {
  if (!value.isFinite) return '—';
  if (value.abs() < 1000) {
    return NumberFormat.decimalPatternDigits(
      locale: localeName,
      decimalDigits: 2,
    ).format(value);
  }
  return NumberFormat.compact(locale: localeName).format(value);
}

String formatTimestamp(
  DateTime? value, {
  DateTime? now,
  String localeName = 'en_US',
}) {
  final words = _timeWords(localeName);
  if (value == null) return words.unknown;
  final local = value.toLocal();
  final current = (now ?? DateTime.now()).toLocal();
  final difference = current.difference(local);

  if (difference.inSeconds < 45 && difference.inSeconds >= 0) {
    return words.justNow;
  }
  if (difference.inMinutes < 60 && difference.inMinutes >= 0) {
    return '${difference.inMinutes}${words.minutesAgo}';
  }
  final sameDay =
      local.year == current.year &&
      local.month == current.month &&
      local.day == current.day;
  if (sameDay) {
    return '${_two(local.hour)}:${_two(local.minute)}';
  }
  return DateFormat.yMd(localeName).add_Hm().format(local);
}

String formatFullTimestamp(DateTime? value, {String localeName = 'en_US'}) {
  if (value == null) return _timeWords(localeName).unknown;
  return DateFormat.yMd(localeName).add_Hm().format(value.toLocal());
}

String _two(int value) => value.toString().padLeft(2, '0');

/// Parses a user-entered decimal amount without guessing between currencies.
///
/// Accepts both `1,234.56` and `1.234,56`. A lone separator followed by three
/// digits is treated as grouping; otherwise it is a decimal separator.
double? parseAmountInput(String raw) {
  var value = raw.trim().replaceAll(RegExp(r'\s'), '').replaceAll('\u00a0', '');
  if (value.isEmpty) return null;
  if (value.contains(',') && value.contains('.')) {
    final lastComma = value.lastIndexOf(',');
    final lastDot = value.lastIndexOf('.');
    value = lastComma > lastDot
        ? value.replaceAll('.', '').replaceAll(',', '.')
        : value.replaceAll(',', '');
  } else if (value.contains(',')) {
    final parts = value.split(',');
    value = parts.length == 2 && parts[1].length != 3
        ? value.replaceAll(',', '.')
        : value.replaceAll(',', '');
  }
  return double.tryParse(value);
}

class _TimeWords {
  const _TimeWords(this.justNow, this.minutesAgo, this.unknown);

  final String justNow;
  final String minutesAgo;
  final String unknown;
}

_TimeWords _timeWords(String localeName) {
  final language = localeName.toLowerCase().split(RegExp(r'[_-]')).first;
  return switch (language) {
    'tr' => const _TimeWords('az önce', ' dk önce', 'Bilinmiyor'),
    'ru' => const _TimeWords('только что', ' мин назад', 'Неизвестно'),
    'es' => const _TimeWords('ahora mismo', ' min atrás', 'Desconocido'),
    'fr' => const _TimeWords('à l’instant', ' min', 'Inconnu'),
    'zh' => const _TimeWords('刚刚', '分钟前', '未知'),
    'ja' => const _TimeWords('たった今', '分前', '不明'),
    'pt' => const _TimeWords('agora mesmo', ' min atrás', 'Desconhecido'),
    _ => const _TimeWords('just now', 'm ago', 'Unknown'),
  };
}

int _decimalsFor(Currency currency, double absolute) {
  if (absolute == 0) return 2;
  if (currency.isCrypto) {
    if (absolute >= 1000) return 2;
    if (absolute >= 1) return 4;
    if (absolute >= 0.01) return 6;
    return 8;
  }
  if (currency.isMetal) {
    if (absolute >= 100) return 2;
    if (absolute >= 0.01) return 4;
    return 6;
  }
  if (absolute > 0 && absolute < 0.0001) return 8;
  if (absolute > 0 && absolute < 0.01) return 6;
  return 2;
}

String _decimalSeparator(String localeName) {
  final language = localeName.toLowerCase().split(RegExp(r'[_-]')).first;
  return switch (language) {
    'tr' || 'ru' || 'es' || 'fr' || 'pt' => ',',
    _ => '.',
  };
}

String _trimTrailingZeros(
  String value, {
  required int minimumDecimals,
  required String separator,
}) {
  if (!value.contains(separator)) return value;
  var result = value;
  while (result.endsWith('0') &&
      result.length - result.lastIndexOf(separator) - 1 > minimumDecimals) {
    result = result.substring(0, result.length - 1);
  }
  return result;
}
