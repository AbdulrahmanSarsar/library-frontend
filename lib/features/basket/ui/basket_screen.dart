import 'package:flutter/material.dart';

import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/empty_illustration.dart';

import 'package:library_app/features/catalog/ui/widget/catalog_book_cover.dart';

import '../data/library_cart.dart';
import 'cart_feedback.dart';

import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/basket/ui/return_date_sheet.dart';
import 'package:library_app/features/checkout/ui/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = LibraryCart.shared;
  final Map<int, String> _dates = {};

  @override
  void initState() {
    super.initState();
    _cart.addListener(_onCartChanged);
  }

  void _onCartChanged() {
    final ids = _cart.lines
        .where((line) => !line.book.isSale)
        .map((line) => line.book.id)
        .toSet();
    setState(() => _dates.removeWhere((id, _) => !ids.contains(id)));
  }

  @override
  void dispose() {
    _cart.removeListener(_onCartChanged);
    super.dispose();
  }

  String _returnDate(int id) {
    final now = DateTime.now();
    final fallback = DateTime(now.year, now.month, now.day + 14);
    final date = _dates[id];
    return isValidRentalDate(date)
        ? date!
        : fallback.toIso8601String().split('T').first;
  }

  String _displayDate(String isoDate) =>
      MaterialLocalizations.of(context)
          .formatCompactDate(DateTime.parse(isoDate));

  int get _totalBooksCount =>
      _cart.lines.fold(0, (sum, item) => sum + item.quantity);

  num get _totalPrice =>
      _cart.lines.fold(0, (sum, item) => sum + item.book.price * item.quantity);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final items = _cart.lines;
    final dates = [
      for (final line in items)
        if (!line.book.isSale) _returnDate(line.book.id),
    ]..sort();
    final saleCount = items
        .where((line) => line.book.isSale)
        .fold<int>(0, (sum, line) => sum + line.quantity);
    final rentCount = _totalBooksCount - saleCount;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          words(context, 'سلة الطلبات', 'Cart'),
          style: const TextStyle(
            color: AppColors.darkest,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // عداد الكتب المرتبط تلقائياً بالقائمة
          Center(
            child: Container(
              margin: const EdgeInsetsDirectional.only(end: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                t.booksCount(_totalBooksCount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? EmptyIllustration(
              kind: EmptyKind.cart,
              title: words(context, 'سلة الكتب فارغة', 'Your cart is empty'),
              subtitle: words(
                context,
                'أضف كتاباً من المكتبة للبدء.',
                'Add a book from the library to get started.',
              ),
            )
          : SingleChildScrollView(
              // مسافة سفلية 100 حتى لا يغطي الشريط السفلي العائم على زر إتمام الطلب
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              child: Column(
                children: [
                  // 1. قائمة بطاقات الكتب في السلة
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _buildCartItemCard(item, index, t);
                    },
                  ),

                  const SizedBox(height: 20),

                  // 2. بطاقة ملخص الطلب (عدد النسخ، أول موعد إرجاع، المجموع)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkest.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          label: t.totalCopies,
                          value: '$_totalBooksCount',
                        ),
                        if (saleCount > 0) ...[
                          const SizedBox(height: 10),
                          _buildSummaryRow(
                            label: words(
                              context,
                              'نسخ شراء',
                              'Purchase copies',
                            ),
                            value: '$saleCount',
                          ),
                        ],
                        if (rentCount > 0) ...[
                          const SizedBox(height: 10),
                          if (saleCount > 0)
                            _buildSummaryRow(
                              label: words(
                                context,
                                'نسخ استعارة',
                                'Rental copies',
                              ),
                              value: '$rentCount',
                            ),
                          if (saleCount > 0) const SizedBox(height: 10),
                          _buildSummaryRow(
                            label: t.earliestReturnDate,
                            value: _displayDate(dates.first),
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            color: AppColors.lightest,
                            thickness: 1.5,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t.total,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkest,
                              ),
                            ),
                            Text(
                              '$_totalPrice SYP',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 3. زر متابعة لإتمام الطلب
                  PremiumButton(
                    text: t.proceedToCheckout,
                    onTap: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(
                            totalBooks: _totalBooksCount,
                            totalPrice: _totalPrice,
                            dates: {
                              for (final line in items)
                                if (!line.book.isSale)
                                  line.book.id: _returnDate(line.book.id),
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  // بطاقة الكتاب الواحد داخل السلة
  Widget _buildCartItemCard(CartLine item, int index, AppLocalizations t) {
    return PremiumCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // غلاف الكتاب المصغّر
          Container(
            width: 55,
            height: 75,
            decoration: BoxDecoration(
              color: [
                AppColors.primary,
                AppColors.dark,
                AppColors.mid,
              ][index % 3],
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: CatalogBookCover(
              bookId: item.book.id,
              title: item.book.title,
              coverUrl: item.book.coverUrl,
              placeholder: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // تفاصيل الكتاب وموعد الإرجاع
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.book.author} • ${item.book.price} SYP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                // Sale copies never receive or display a return date.
                if (item.book.isSale)
                  Text(
                    words(
                      context,
                      'شراء • بلا إرجاع',
                      'Purchase • no return date',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () async {
                      final newDate = await showReturnDatePickerSheet(
                        context,
                        bookTitle: item.book.title,
                        initialDate: DateTime.parse(_returnDate(item.book.id)),
                      );
                      if (mounted &&
                          newDate != null &&
                          _cart.lines.any(
                            (line) =>
                                line.book.id == item.book.id &&
                                !line.book.isSale,
                          )) {
                        setState(() {
                          _dates[item.book.id] = newDate;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${t.returnPrefix} ${_displayDate(_returnDate(item.book.id))}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.edit_rounded,
                            size: 11,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // أزرار التحكم بالكمية (- 1 +)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.lightest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildQtyButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _cart.decrease(item.book),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.darkest,
                    ),
                  ),
                ),
                _buildQtyButton(
                  icon: Icons.add_rounded,
                  onTap: () => addBookWithFeedback(context, item.book),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: AppColors.dark),
      ),
    );
  }

  Widget _buildSummaryRow({required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.darkest,
            ),
          ),
        ),
      ],
    );
  }
}
