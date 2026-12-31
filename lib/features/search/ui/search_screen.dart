import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/catalog/ui/category_books_screen.dart';

import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/core/widgets/empty_illustration.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';

import 'package:library_app/features/catalog/ui/widget/catalog_book_cover.dart';

import 'search_skeleton.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  String _term = '';
  final List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    searchController.text = widget.initialQuery;
    _term = widget.initialQuery.trim();
  }

  void _search(String value) {
    final query = value.trim();
    setState(() {
      _term = query;
      if (query.runes.length >= 2 && query.runes.length <= 255) {
        _recent.remove(query);
        _recent.insert(0, query);
        if (_recent.length > 5) _recent.removeLast();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final queryLength = _term.runes.length;
    String? queryError;
    if (_term.isNotEmpty && queryLength < 2) {
      queryError = words(
        context,
        'اكتب حرفين على الأقل.',
        'Enter at least two characters.',
      );
    } else if (queryLength > 255) {
      queryError = words(
        context,
        'اكتب 255 حرفاً أو أقل.',
        'Enter no more than 255 characters.',
      );
    }

    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.navSearch,
                style: const TextStyle(
                  color: AppColors.darkest,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                maxLength: 255,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: t.searchHint,
                  errorText: queryError,
                  counterText: '',
                  fillColor: Colors.white,
                  filled: true,
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.black54,
                    ),
                    onPressed: () {
                      searchController.clear();
                      _search('');
                    },
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (_term.isNotEmpty && queryError == null)
                ApiContent<
                  ({List<LibraryCategory> categories, List<LibraryBook> books})
                >(
                  key: ValueKey(_term),
                  load: (language) => searchCatalog(_term, language),
                  loading: const SearchSkeleton(),
                  builder: (context, result, retry) {
                    final books = result.books;
                    if (books.isEmpty && result.categories.isEmpty) {
                      return EmptyIllustration(
                        kind: EmptyKind.search,
                        title: words(
                          context,
                          'لا توجد نتائج',
                          'No results found',
                        ),
                        subtitle: words(
                          context,
                          'جرّب اسم كتاب أو مؤلف آخر.',
                          'Try another book title or author.',
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.categories,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkest,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final category in result.categories)
                          PremiumCard(
                            padding: EdgeInsets.zero,
                            radius: 22,
                            child: Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ClassificationBooks(
                                        categoryId: category.id,
                                        categoryName: category.name,
                                      ),
                                    ),
                                  );
                                },
                                title: Text(
                                  category.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: category.booksCount == null
                                    ? null
                                    : Text(t.booksCount(category.booksCount!)),
                                leading: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.lightest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.book,
                                    color: AppColors.primary,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t.books,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkest,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              t.resultsCount(books.length),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: books.length,
                          itemBuilder: (context, i) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: PremiumCard(
                                padding: EdgeInsets.zero,
                                radius: 22,
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: ListTile(
                                    onTap: () {
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).push(
                                        MaterialPageRoute(
                                          builder: (_) => BookDetails(
                                            bookId: books[i].id,
                                            catalogAuthor: books[i].author,
                                          ),
                                        ),
                                      );
                                    },
                                    leading: SizedBox(
                                      width: 32,
                                      height: 44,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: CatalogBookCover(
                                          bookId: books[i].id,
                                          title: books[i].title,
                                          coverUrl: books[i].coverUrl,
                                          placeholder: const Icon(
                                            Icons.menu_book,
                                            color: AppColors.dark,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      books[i].title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${books[i].author} • ${books[i].isSale ? words(context, "شراء", "Purchase") : words(context, "استعارة", "Rental")}',
                                    ),
                                    trailing: Text(
                                      '${books[i].price} SYP',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              if (_term.isEmpty && _recent.isEmpty)
                EmptyIllustration(
                  kind: EmptyKind.search,
                  title: words(
                    context,
                    'اكتشف كتابك القادم',
                    'Find your next book',
                  ),
                  subtitle: words(
                    context,
                    'ابحث عن عنوان أو مؤلف أو تصنيف.',
                    'Search by title, author or category.',
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                t.recentSearches,
                style: const TextStyle(
                  color: AppColors.dark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final query in _recent)
                    ActionChip(
                      backgroundColor: Colors.white,
                      label: Text(query),
                      onPressed: () {
                        searchController.text = query;
                        _search(query);
                      },
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
