import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';

import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/basket/ui/cart_feedback.dart';

import 'widget/catalog_book_cover.dart';
import 'widget/widgets/book_details_skeleton.dart';

class BookDetails extends StatefulWidget {
  const BookDetails({
    super.key,
    this.bookId,
    this.catalogAuthor,
    this.loadBook = fetchBook,
  });
  final int? bookId;
  final String? catalogAuthor;
  final Future<LibraryBook> Function(int, String) loadBook;

  String _authorName(LibraryBook book) =>
      book.author.isNotEmpty ? book.author : (catalogAuthor?.trim() ?? '');
  @override
  State<BookDetails> createState() => _BookDetailsState();
}

class _BookDetailsState extends State<BookDetails> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
                  Icons.favorite_border_rounded,
                  color: AppColors.darkest,
                  size: 22,
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      words(
                        context,
                        'المفضلة لسه مو مربوطة.',
                        'Favorites are not connected yet.',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: widget.bookId == null
          ? Center(
              child: Text(
                words(
                  context,
                  'افتح الكتاب من الكتالوج.',
                  'Open the book from the catalog.',
                ),
              ),
            )
          : ApiContent<LibraryBook>(
              key: ValueKey(widget.bookId),
              load: (language) => widget.loadBook(widget.bookId!, language),
              loading: const SingleChildScrollView(
                child: BookDetailsSkeleton(),
              ),
              builder: (context, book, retry) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: CatalogBookCover(
                          bookId: book.id,
                          title: book.title,
                          coverUrl: book.coverUrl,
                          width: 240,
                          height: 300,
                          placeholder: _coverPlaceholder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Column(
                        children: [
                          Text(
                            book.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget._authorName(book).isEmpty
                                ? words(
                                    context,
                                    'اسم المؤلف غير متاح',
                                    'Author unavailable',
                                  )
                                : widget._authorName(book),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: AppColors.light.withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkest.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          book.categoryName ?? '—',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              title: t.publishedYear,
                              value: book.publishYear?.toString() ?? '—',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoCard(
                              title: t.available,
                              value: t.copiesCount(book.quantity),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoCard(
                              title: book.isSale
                                  ? words(
                                      context,
                                      'سعر الشراء',
                                      'Purchase price',
                                    )
                                  : t.rentalPrice,
                              value: '${book.price} SYP',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.aboutBook,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkest,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              book.description.isEmpty ? '—' : book.description,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      PremiumButton(
                        text: book.isSale
                            ? words(
                                context,
                                'شراء • إضافة إلى السلة',
                                'Buy • Add to cart',
                              )
                            : words(
                                context,
                                'استعارة • إضافة إلى السلة',
                                'Rent • Add to cart',
                              ),
                        icon: Icons.shopping_bag_rounded,
                        onTap: () => addBookWithFeedback(
                          context,
                          book,
                          showSuccess: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _coverPlaceholder() => const SizedBox(
    width: 240,
    height: 300,
    child: ColoredBox(
      color: AppColors.light,
      child: Icon(Icons.menu_book, size: 48),
    ),
  );

  Widget _buildInfoCard({required String title, required String value}) {
    return PremiumCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.darkest,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
