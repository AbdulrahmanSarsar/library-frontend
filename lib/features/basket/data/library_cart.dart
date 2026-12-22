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
