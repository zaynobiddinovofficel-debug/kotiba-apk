class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.title,
    required this.note,
    required this.amount,
    required this.currency,
    required this.amountUzs,
    required this.category,
    required this.spentAt,
    required this.exchangeRate,
  });

  final String id;
  final String title;
  final String note;
  final num amount;
  final String currency;
  final num amountUzs;
  final String category;
  final DateTime? spentAt;
  final num exchangeRate;

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim(),
      note: (json['note'] ?? '').toString().trim(),
      amount: _asNum(json['amount']),
      currency: (json['currency'] ?? 'UZS').toString().trim().toUpperCase(),
      amountUzs: _asNum(json['amountUzs']),
      category: (json['category'] ?? 'other').toString().trim(),
      spentAt: _asDateTime(json['spentAt']),
      exchangeRate: _asNum(json['exchangeRate'], fallback: 1),
    );
  }

  String get displayAmount {
    final value = amount % 1 == 0 ? amount.toInt().toString() : amount.toString();
    switch (currency) {
      case 'USD':
        return '\$$value';
      case 'EUR':
        return 'EUR $value';
      case 'RUB':
        return 'RUB $value';
      default:
        return '$value so\'m';
    }
  }
}

num _asNum(dynamic value, {num fallback = 0}) {
  if (value is num) {
    return value;
  }
  return num.tryParse('${value ?? ''}') ?? fallback;
}

DateTime? _asDateTime(dynamic value) {
  if (value is String && value.trim().isNotEmpty) {
    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }
  return null;
}
