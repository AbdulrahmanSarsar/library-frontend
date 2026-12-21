import 'package:flutter/material.dart';

import '../../../core/widgets/api_content.dart';
import '../../basket/data/library_cart.dart';
import '../data/categories_api.dart';
import 'widget/widgets/book_details_skeleton.dart';

class BookDetails extends StatelessWidget {
  const BookDetails({super.key, this.bookId});
  final int? bookId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(words(context, 'تفاصيل الكتاب', 'Book details')),
    ),
    body: bookId == null
        ? Center(
            child: Text(
              words(
                context,
                'افتح الكتاب من الكتالوج أو البحث.',
                'Open this book from the catalog or search.',
              ),
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ApiContent<LibraryBook>(
                key: ValueKey(bookId),
                load: (language) => fetchBook(bookId!, language),
                loading: const BookDetailsSkeleton(),
                builder: (context, book, retry) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (book.coverUrl != null && book.coverUrl!.isNotEmpty)
                      Image.network(
                        book.coverUrl!,
                        height: 190,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.menu_book, size: 60),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Icon(Icons.menu_book, size: 64),
                      ),
                    Text(
                      book.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(book.author),
                    Text('${book.price} SYP'),
                    const SizedBox(height: 8),
                    Text(book.description),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: book.quantity == 0
                          ? null
                          : () {
                              final added = LibraryCart.shared.add(book);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? words(
                                            context,
                                            'انضاف للسلة',
                                            'Added to cart',
                                          )
                                        : words(
                                            context,
                                            'وصلت للحدّ المسموح أو الكمية المتوفرة',
                                            'Cart or stock limit reached',
                                          ),
                                  ),
                                ),
                              );
                            },
                      child: Text(
                        book.quantity > 0
                            ? words(context, 'ضيف للسلة', 'Add to cart')
                            : words(context, 'غير متاح', 'Unavailable'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
  );
}
