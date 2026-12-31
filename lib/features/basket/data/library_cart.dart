import 'package:flutter/foundation.dart';

import '../../catalog/data/categories_api.dart';

enum CartAddResult { added, insufficientStock, copiesLimit, titlesLimit }

class CartLine {
  const CartLine(this.book, this.quantity);
  final LibraryBook book;
  final int quantity;
}

class LibraryCart extends ChangeNotifier {
  static final shared = LibraryCart();
  final Map<int, CartLine> _lines = {};
  List<CartLine> get lines => List.unmodifiable(_lines.values);

  bool add(LibraryBook book) => addWithResult(book) == CartAddResult.added;

  CartAddResult addWithResult(LibraryBook book) {
    final current = _lines[book.id]?.quantity ?? 0;
    if (current >= book.quantity) return CartAddResult.insufficientStock;
    if (current >= 3) return CartAddResult.copiesLimit;
    if (!_lines.containsKey(book.id) && _lines.length >= 10) {
      return CartAddResult.titlesLimit;
    }
    _lines[book.id] = CartLine(book, current + 1);
    notifyListeners();
    return CartAddResult.added;
  }

  void decrease(LibraryBook book) {
    final quantity = _lines[book.id]?.quantity ?? 0;
    if (quantity <= 1) {
      _lines.remove(book.id);
    } else {
      _lines[book.id] = CartLine(book, quantity - 1);
    }
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}

/// A rental return deadline is 1–30 calendar days from today. UTC-normalized
/// date-only values avoid daylight-saving differences in the day count.
bool isValidRentalDate(String? value, {DateTime? now}) {
  if (value == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return false;
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null || parsed.toIso8601String().split('T').first != value) {
    return false;
  }
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return days >= 1 && days <= 30;
}

/// Server derives the order's transaction types from the actual book records.
/// Sale items explicitly send a null return date; rental dates are mandatory.
List<Map<String, dynamic>>? buildOrderItems(
  List<CartLine> lines,
  Map<int, String> dates, {
  DateTime? now,
}) {
  if (lines.isEmpty ||
      lines.any(
        (line) =>
            !line.book.isSale &&
            !isValidRentalDate(dates[line.book.id], now: now),
      )) {
    return null;
  }
  return [
    for (final line in lines)
      {
        'book_id': line.book.id,
        'quantity': line.quantity,
        'return_date': line.book.isSale ? null : dates[line.book.id],
      },
  ];
}
