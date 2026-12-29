/// The kinds of units supported by the calculator and quick conversion.
enum CurrencyKind { fiat, crypto, metal }

/// A selectable currency or crypto asset.
///
/// Crypto assets use their common ticker (`BTC`) as [code] and keep the
/// CoinGecko identifier separately so API concerns do not leak into the UI.
class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.kind,
    this.coinGeckoId,
  });

  final String code;
  final String name;
  final String symbol;
  final CurrencyKind kind;
  final String? coinGeckoId;

  bool get isCrypto => kind == CurrencyKind.crypto;
  bool get isFiat => kind == CurrencyKind.fiat;
  bool get isMetal => kind == CurrencyKind.metal;
  String get kindLabel => switch (kind) {
    CurrencyKind.fiat => 'Fiat',
    CurrencyKind.crypto => 'Crypto',
    CurrencyKind.metal => 'Metal',
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  Map<String, Object?> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
    'kind': kind.name,
    'coinGeckoId': coinGeckoId,
  };

  /// Parses both the current object format and legacy bare-code values.
  static Currency? fromJson(Object? value) {
    if (value is String) {
      final code = value.trim().toUpperCase();
      if (code.isEmpty) return null;
      return Currency(
        code: code,
        name: code,
        symbol: code,
        kind: CurrencyKind.fiat,
      );
    }
    if (value is! Map) return null;
    final json = Map<String, Object?>.from(value);
    final code = json['code'];
    final name = json['name'];
    final symbol = json['symbol'];
    final kind = json['kind'];
    if (code is! String || code.trim().isEmpty) return null;
    final normalized = code.trim().toUpperCase();
    final parsedKind = switch (kind) {
      'crypto' => CurrencyKind.crypto,
      'metal' => CurrencyKind.metal,
      _ => CurrencyKind.fiat,
    };
    final rawId = json['coinGeckoId'];
    return Currency(
      code: normalized,
      name: name is String && name.trim().isNotEmpty ? name : normalized,
      symbol: symbol is String && symbol.isNotEmpty ? symbol : normalized,
      kind: parsedKind,
      coinGeckoId: rawId is String && rawId.trim().isNotEmpty
          ? rawId.trim()
          : null,
    );
  }

  @override
  String toString() => '$code ($name)';
}
