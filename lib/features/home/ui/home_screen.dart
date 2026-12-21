import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';

import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../search/ui/search_screen.dart';

import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/catalog/ui/category_books_screen.dart';
import 'package:library_app/features/catalog/ui/widget/book_card.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  late Future<List<LibraryCategory>> _categoriesFuture;
  String? _categoriesLanguage;
  int? _selectedCategoryId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final languageCode = Localizations.localeOf(context).languageCode;
    if (_categoriesLanguage != languageCode) {
      _categoriesLanguage = languageCode;
      _categoriesFuture = fetchCategories(languageCode);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.light,
                        child: Text(
                          '•',
                          style: TextStyle(
                            color: AppColors.darkest,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.goodEvening,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            words(context, 'مكتبتك', 'Your library'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (query) => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => SearchScreen(initialQuery: query),
                  ),
                ),
                decoration: InputDecoration(
                  hintText: t.searchHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                t.categories,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<LibraryCategory>>(
                future: _categoriesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ShimmerEffect(
                      child: SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: 4,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, __) => const Center(
                            child: SkeletonBox(
                              height: 36,
                              width: 68,
                              radius: 25,
                            ),
                          ),
                        ),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return TextButton(
                      onPressed: () => setState(() {
                        _categoriesFuture = fetchCategories(
                          _categoriesLanguage!,
                        );
                      }),
                      child: Text(t.retry),
                    );
                  } else {
                    final categories =
                        snapshot.data ?? const <LibraryCategory>[];

                    return SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = index == 0
                              ? null
                              : categories[index - 1];

                          return ChoiceChip(
                            label: Text(category?.name ?? t.catAll),
                            selected: _selectedCategoryId == category?.id,
                            onSelected: (_) {
                              setState(
                                () => _selectedCategoryId = category?.id,
                              );
                            },
                          );
                        },
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.availableNow,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkest,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClassificationBooks(
                            categoryId: _selectedCategoryId,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      t.seeAll,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ApiContent<List<LibraryBook>>(
                key: ValueKey(_selectedCategoryId),
                load: (language) =>
                    fetchBooks(language, categoryId: _selectedCategoryId),
                loading: const ShimmerEffect(
                  child: SizedBox(
                    height: 220,
                    child: Row(
                      children: [
                        SkeletonBox(width: 135, height: 210, radius: 20),
                        SizedBox(width: 12),
                        SkeletonBox(width: 135, height: 210, radius: 20),
                      ],
                    ),
                  ),
                ),
                builder: (context, books, retry) => books.isEmpty
                    ? AppStateView.empty(context)
                    : SizedBox(
                        height: 270,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: books.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return BookCard(
                              title: book.title,
                              author: book.author,
                              price: '${book.price} SYP',
                              available: t.availableCount(book.quantity),
                              width: 135,
                              onTap: () =>
                                  Navigator.of(
                                    context,
                                    rootNavigator: true,
                                  ).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          BookDetails(bookId: book.id),
                                    ),
                                  ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
