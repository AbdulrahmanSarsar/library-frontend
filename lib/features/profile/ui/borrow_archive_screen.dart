import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/catalog/ui/widget/catalog_book_cover.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../../orders/data/orders_api.dart';
import '../../orders/ui/order_details.dart';
import '../data/reader_library.dart';

class BorrowArchiveScreen extends StatefulWidget {
  const BorrowArchiveScreen({super.key, this.api});
  final OrdersApi? api;

  @override
  State<BorrowArchiveScreen> createState() => _BorrowArchiveScreenState();
}

class _BorrowArchiveScreenState extends State<BorrowArchiveScreen> {
  int selectedTabIndex = 0;

  Future<ReaderLibrary> _load(String language) =>
      ReaderLibrary.load(widget.api ?? OrdersApi(LibraryApi.shared), language);

  Map<String, dynamic> _card(ReaderBorrow borrow, AppLocalizations t) {
    final now = DateTime.now();
    final overdue = borrow.overdue(now);
    final days = borrow.daysLeft(now);
    final date = borrow.dueDate;
    return {
      'title': borrow.title.isEmpty
          ? words(context, 'كتاب', 'Book')
          : borrow.title,
      'author': borrow.author,
      'bookId': borrow.bookId,
      'orderId': borrow.orderId,
      'coverUrl': borrow.coverUrl,
      'dueText': date == null
          ? '—'
          : t.returnBy(
              MaterialLocalizations.of(context).formatMediumDate(date),
            ),
      'days': days?.abs().toString() ?? '—',
      'unitKey': overdue ? 'late' : 'days',
      'status': overdue ? 'overdue' : 'current',
      'coverColor': AppColors.primary,
      'ringColor': overdue ? AppColors.error : AppColors.primary,
      'progress': borrow.progress(now),
      'quantity': borrow.quantity,
    };
  }

  Future<void> _openBorrow(
    Map<String, dynamic> book, {
    bool borrowAgain = false,
  }) async {
    final id = book['bookId'] as int?;
    if (borrowAgain && id != null) {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              BookDetails(bookId: id, catalogAuthor: book['author'] as String?),
        ),
      );
    } else {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(
            orderId: book['orderId'] as int,
            api: widget.api,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final List<String> tabs = [t.tabActive, t.tabReturned, t.tabOverdue];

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
          t.borrowArchive,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: ApiContent<ReaderLibrary>(
        load: _load,
        loading: const BorrowingsSkeleton(),
        builder: (context, library, reload) {
          final now = DateTime.now();
          final active = library.borrows.where((b) => !b.returned).toList()
            ..sort(
              (a, b) => (a.dueDate ?? DateTime(9999)).compareTo(
                b.dueDate ?? DateTime(9999),
              ),
            );
          final returned = library.borrows.where((b) => b.returned).toList()
            ..sort((a, b) => b.returnedAt!.compareTo(a.returnedAt!));
          final displayed = selectedTabIndex == 1
              ? returned
              : selectedTabIndex == 2
              ? active.where((b) => b.overdue(now)).toList()
              : active;
          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _buildFilterTabs(tabs),
                const SizedBox(height: 18),
                if (displayed.isEmpty)
                  AppStateView.empty(
                    context,
                    title: words(context, 'لا توجد استعارات', 'No borrowings'),
                    subtitle: words(
                      context,
                      'ستظهر كتبك المستعارة هنا بعد استلام الطلب.',
                      'Your borrowed books will appear after you receive an order.',
                    ),
                  ),
                for (final borrow in displayed)
                  selectedTabIndex == 1
                      ? _buildRecentlyReturnedCard(_card(borrow, t), t)
                      : _buildActiveBookCard(_card(borrow, t), t),
                if (selectedTabIndex == 0 && returned.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    t.recentlyReturned,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...returned
                      .take(5)
                      .map(
                        (borrow) =>
                            _buildRecentlyReturnedCard(_card(borrow, t), t),
                      ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterTabs(List<String> tabs) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool isSelected = selectedTabIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTabIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkest.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.dark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveBookCard(Map<String, dynamic> book, AppLocalizations t) {
    final bool isOverdue = book['status'] == 'overdue';
    final Color ringColor = book['ringColor'] as Color;
    final String unitLabel = book['unitKey'] == 'late' ? t.late : t.days;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        onTap: () => _openBorrow(book),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 58,
              decoration: BoxDecoration(
                color: book['coverColor'] as Color,
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: CatalogBookCover(
                bookId: book['bookId'] as int?,
                title: book['title'] as String,
                coverUrl: book['coverUrl'] as String?,
                placeholder: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] as String,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${book['dueText']} • ${t.booksItemsCount(book['quantity'] as int)}',
                    style: TextStyle(
                      color: isOverdue ? AppColors.error : Colors.black54,
                      fontSize: 12,
                      fontWeight: isOverdue ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: book['progress'] as double,
                      strokeWidth: 3.5,
                      backgroundColor: AppColors.lightest,
                      valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${book['days']}',
                        style: TextStyle(
                          color: isOverdue
                              ? AppColors.error
                              : AppColors.darkest,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        unitLabel,
                        style: TextStyle(
                          color: isOverdue ? AppColors.error : Colors.black54,
                          fontSize: 9.5,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentlyReturnedCard(
    Map<String, dynamic> book,
    AppLocalizations t,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 58,
              decoration: BoxDecoration(
                color: book['coverColor'] as Color,
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: CatalogBookCover(
                bookId: book['bookId'] as int?,
                title: book['title'] as String,
                coverUrl: book['coverUrl'] as String?,
                placeholder: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] as String,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deliveredBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: AppColors.delivered,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            t.returned,
                            style: const TextStyle(
                              color: AppColors.delivered,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: TextButton(
                onPressed: book['bookId'] == null
                    ? null
                    : () => _openBorrow(book, borrowAgain: true),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.lightest,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  t.borrowAgain,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
