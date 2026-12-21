import 'package:flutter/material.dart';

import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../data/categories_api.dart';
import 'book_details_screen.dart';
import 'widget/widgets/category_books_skeleton.dart';

class ClassificationBooks extends StatefulWidget {
  const ClassificationBooks({super.key, this.categoryId, this.categoryName});
  final int? categoryId;
  final String? categoryName;
  @override
  State<ClassificationBooks> createState() => _ClassificationBooksState();
}

class _ClassificationBooksState extends State<ClassificationBooks> {
  int _page = 1;
  bool _available = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.categoryName ?? words(context, 'الكتب', 'Books')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: Text(words(context, 'المتاح فقط', 'Available only')),
          value: _available,
          onChanged: (v) => setState(() {
            _available = v;
            _page = 1;
          }),
        ),
        ApiContent<({List<LibraryBook> books, int lastPage})>(
          key: ValueKey((_page, _available, widget.categoryId)),
          load: (language) => fetchBookPage(
            language,
            categoryId: widget.categoryId,
            page: _page,
            availableOnly: _available,
          ),
          loading: const CategoryBooksSkeleton(showFilters: false),
          builder: (context, result, retry) => Column(
            children: [
              if (result.books.isEmpty) AppStateView.empty(context),
              for (final book in result.books)
                ListTile(
                  title: Text(book.title),
                  subtitle: Text('${book.author} • ${book.price} SYP'),
                  trailing: Text(
                    book.quantity > 0
                        ? '${book.quantity}'
                        : words(context, 'غير متاح', 'Unavailable'),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => BookDetails(bookId: book.id),
                    ),
                  ),
                ),
              if (_page > 1 || result.lastPage > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                      child: Text(words(context, 'السابق', 'Previous')),
                    ),
                    Text('$_page'),
                    TextButton(
                      onPressed: _page < result.lastPage
                          ? () => setState(() => _page++)
                          : null,
                      child: Text(words(context, 'التالي', 'Next')),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
