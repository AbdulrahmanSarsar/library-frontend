import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';

import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/core/widgets/app_state_view.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';

import 'book_details_screen.dart';
import 'widget/book_card.dart';
import 'widget/widgets/category_books_skeleton.dart';

class ClassificationBooks extends StatefulWidget {
  const ClassificationBooks({super.key, this.categoryId, this.categoryName});
  final int? categoryId;
  final String? categoryName;
  @override
  State<ClassificationBooks> createState() => _ClassificationBooksState();
}

class _ClassificationBooksState extends State<ClassificationBooks> {
  int _selectedFilterIndex = 0;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final List<String> filters = [
      t.filterAvailable,
      t.filterLatest,
      t.filterPrice,
    ];

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkest.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.darkest,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          widget.categoryName ?? t.books,
          style: const TextStyle(
            color: AppColors.darkest,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 6.0,
            ),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkest.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.filter_list_rounded,
                  color: AppColors.darkest,
                  size: 22,
                ),
                onPressed: () => setState(() {
                  _selectedFilterIndex = 0;
                  _page = 1;
                }),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final bool isSelected = _selectedFilterIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilterIndex = index;
                        _page = 1;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [AppColors.mid, AppColors.dark],
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkest.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        filters[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.darkest,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ApiContent<({List<LibraryBook> books, int lastPage})>(
                key: ValueKey((widget.categoryId, _selectedFilterIndex, _page)),
                load: (language) => fetchBookPage(
                  language,
                  categoryId: widget.categoryId,
                  page: _page,
                  availableOnly: _selectedFilterIndex == 0,
                  sort: _selectedFilterIndex == 2 ? 'price' : null,
                ),
                loading: const CategoryBooksSkeleton(showFilters: false),
                builder: (context, result, retry) => Column(
                  children: [
                    Expanded(
                      child: result.books.isEmpty
                          ? AppStateView.empty(context)
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 0.62,
                                  ),
                              itemCount: result.books.length,
                              itemBuilder: (context, index) {
                                final book = result.books[index];
                                return BookCard(
                                  width: double.infinity,
                                  title: book.title,
                                  bookId: book.id,
                                  coverUrl: book.coverUrl,
                                  author: book.author,
                                  price: '${book.price} SYP',
                                  available:
                                      '${book.isSale ? words(context, "شراء", "Purchase") : words(context, "استعارة", "Rental")} • ${t.availableCount(book.quantity)}',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => BookDetails(
                                        bookId: book.id,
                                        catalogAuthor: book.author,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    if (_page > 1 || result.lastPage > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: words(context, 'السابق', 'Previous'),
                            onPressed: _page > 1
                                ? () => setState(() => _page--)
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('$_page / ${result.lastPage}'),
                          IconButton(
                            tooltip: words(context, 'التالي', 'Next'),
                            onPressed: _page < result.lastPage
                                ? () => setState(() => _page++)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
