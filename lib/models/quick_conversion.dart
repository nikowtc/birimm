/// One recent Quick Conversion, persisted locally.
class QuickConversionRecord {
  const QuickConversionRecord({
    required this.amount,
    required this.fromCode,
    required this.toCode,
    required this.createdAt,
  });

  final String amount;
  final String fromCode;
  final String toCode;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'amount': amount,
    'from': fromCode,
    'to': toCode,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  static QuickConversionRecord? fromJson(Object? value) {
    if (value is! Map) return null;
    final json = Map<String, Object?>.from(value);
    final amount = json['amount'];
    final from = json['from'];
    final to = json['to'];
    final rawCreatedAt = json['createdAt'];
    final createdAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt)
        : null;
    if (amount is! String ||
        amount.trim().isEmpty ||
        from is! String ||
        from.trim().isEmpty ||
        to is! String ||
        to.trim().isEmpty ||
        createdAt == null) {
      return null;
    }
    return QuickConversionRecord(
      amount: amount.trim(),
      fromCode: from.trim().toUpperCase(),
      toCode: to.trim().toUpperCase(),
      createdAt: createdAt.toUtc(),
    );
  }
}
