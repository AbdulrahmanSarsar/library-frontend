import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/features/basket/data/library_cart.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';

void addBookWithFeedback(
  BuildContext context,
  LibraryBook book, {
  bool showSuccess = false,
}) {
  final result = LibraryCart.shared.addWithResult(book);
  if (result == CartAddResult.added && !showSuccess) return;
  final message = switch (result) {
    CartAddResult.added => AppLocalizations.of(context)!.addedToBorrowCart,
    CartAddResult.insufficientStock => words(
      context,
      'الكمية المتوفرة من "${book.title}" هي ${book.quantity} فقط.',
      'Available quantity for "${book.title}" is only ${book.quantity}.',
    ),
    CartAddResult.copiesLimit => words(
      context,
      'الحد الأقصى لاستعارة الكتاب هو 3 نسخ بالطلب الواحد.',
      'You can borrow at most 3 copies per book in one order.',
    ),
    CartAddResult.titlesLimit => words(
      context,
      'الحد الأقصى للطلب الواحد هو 10 كتب مختلفة.',
      'One order can contain at most 10 different books.',
    ),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.dark),
    );
}
