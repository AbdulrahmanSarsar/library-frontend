import 'package:flutter/material.dart';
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
    CartAddResult.added =>
      book.isSale
          ? words(context, 'تمت الإضافة إلى السلة', 'Added to cart')
          : words(
              context,
              'تمت إضافة الاستعارة إلى السلة',
              'Rental added to cart',
            ),
    CartAddResult.insufficientStock => words(
      context,
      'الكمية المتوفرة من "${book.title}" هي ${book.quantity} فقط.',
      'Available quantity for "${book.title}" is only ${book.quantity}.',
    ),
    CartAddResult.copiesLimit => words(
      context,
      'الحد الأقصى للكتاب هو 3 نسخ بالطلب الواحد.',
      'You can order at most 3 copies per book in one order.',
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
