import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';

import '../../catalog/data/categories_api.dart';
import '../../catalog/ui/widget/book_card.dart';
import '../../catalog/ui/widget/widgets/category_books_skeleton.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/empty_illustration.dart';
import '../../../core/widgets/shimmer_skeletons.dart';
import '../../../core/network/library_api.dart';
import '../data/favorites_api.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, this.api});
  final FavoritesApi? api;
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _page = 1;
  final Set<int> _busy = {};
  FavoritesApi get _api => widget.api ?? FavoritesApi(LibraryApi.shared);

  Future<void> _remove(
    LibraryBook book,
    VoidCallback reload,
    bool lastOnPage,
  ) async {
    if (_busy.contains(book.id)) return;
    setState(() => _busy.add(book.id));
    try {
      await _api.setFavorite(book.id, false, apiLanguage(context));
      if (!mounted) return;
      if (lastOnPage && _page > 1) {
        setState(() => _page--);
      } else {
        reload();
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              words(
                context,
                'تعذر إزالة الكتاب، حاول مجدداً.',
                'Could not remove the book. Try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy.remove(book.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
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
          t.favorites,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ApiContent<({List<LibraryBook> books, int total, int lastPage})>(
          key: ValueKey(_page),
          load: (language) => _api.list(language, page: _page),
          loading: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerEffect(child: SkeletonBox(width: 110, height: 13)),
              SizedBox(height: 12),
              Expanded(child: CategoryBooksSkeleton(showFilters: false)),
            ],
          ),
          builder: (context, result, reload) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.savedBooksCount(result.total),
                style: const TextStyle(
                  color: AppColors.dark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: result.books.isEmpty
                    ? EmptyIllustration(
                        kind: EmptyKind.favorites,
                        title: t.noFavoriteBooks,
                      )
                    : RefreshIndicator(
                        onRefresh: () async => reload(),
                        child: GridView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 32),
                          itemCount: result.books.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.62,
                              ),
                          itemBuilder: (context, index) {
                            final book = result.books[index];
                            return Stack(
                              children: [
                                BookCard(
                                  title: book.title,
                                  author: book.author,
                                  price: '${book.price} SYP',
                                  width: double.infinity,
                                  available: t.availableCount(book.quantity),
                                  coverUrl: book.coverUrl,
                                  bookId: book.id,
                                  onTap: () async {
                                    await Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).push(
                                      MaterialPageRoute(
                                        builder: (_) => BookDetails(
                                          bookId: book.id,
                                          catalogAuthor: book.author,
                                          favoritesApi: _api,
                                        ),
                                      ),
                                    );
                                    if (mounted) reload();
                                  },
                                ),
                                PositionedDirectional(
                                  top: 14,
                                  end: 14,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.favorite_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      tooltip: words(
                                        context,
                                        'إزالة من المفضلة',
                                        'Remove from favorites',
                                      ),
                                      onPressed: _busy.contains(book.id)
                                          ? null
                                          : () => _remove(
                                              book,
                                              reload,
                                              result.books.length == 1,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
              ),
              if (_page > 1 || _page < result.lastPage)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                      child: Text(words(context, 'السابق', 'Previous')),
                    ),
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
      ),
    );
  }
}
