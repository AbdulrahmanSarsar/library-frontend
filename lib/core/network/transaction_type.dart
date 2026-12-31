/// Historical payloads without a transaction type are rental records.
enum TransactionType {
  rent,
  sale;

  static TransactionType fromJson(Object? value) => switch (value) {
    null || 'rent' => TransactionType.rent,
    'sale' => TransactionType.sale,
    _ => throw const FormatException('Unsupported book transaction type'),
  };

  bool get isSale => this == sale;
}

bool isSaleItem(Map<dynamic, dynamic> item) =>
    TransactionType.fromJson(item['transaction_type']).isSale;
