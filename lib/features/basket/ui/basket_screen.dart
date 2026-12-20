import 'package:flutter/material.dart';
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
  // قائمة الكتب في السلة (بيانات مؤقتة لحين الربط مع الباك-إند)
  final List _cartItems = [
    {
      'title': 'The Alchemist',
      'author': 'Paulo Coelho',
      'price': 2500,
      'returnDate': 'Dec 20',
      'qty': 1,
      'color': AppColors.primary,
    },
    {
      'title': 'Men in the Sun',
      'author': 'Ghassan Kanafani',
      'price': 2000,
      'returnDate': 'Dec 27',
      'qty': 1,
      'color': AppColors.dark,
    },
    {
      'title': 'Muqaddimah',
      'author': 'Ibn Khaldun',
      'price': 3000,
      'returnDate': 'Dec 20',
      'qty': 1,
      'color': AppColors.mid,
    },
  ];

  // حساب عدد النسخ الإجمالي تلقائياً لعرضه في الـ AppBar والملخص
  int get _totalBooksCount {
    return _cartItems.fold(0, (sum, item) => sum + (item['qty'] as int));
  }

  // حساب السعر الإجمالي تلقائياً
  int get _totalPrice {
    return _cartItems.fold(
      0,
      (sum, item) => sum + ((item['price'] as int) * (item['qty'] as int)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          t.borrowCart,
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
      body: _cartItems.isEmpty
          ? Center(
              child: Text(
                t.emptyCart,
                style: const TextStyle(
                  color: AppColors.dark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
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
                    itemCount: _cartItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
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
                        const SizedBox(height: 10),
                        _buildSummaryRow(
                          label: t.earliestReturnDate,
                          value: 'Dec 20',
                        ),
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
  Widget _buildCartItemCard(
    Map<String, dynamic> item,
    int index,
    AppLocalizations t,
  ) {
    return PremiumCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // غلاف الكتاب المصغّر
          Container(
            width: 55,
            height: 75,
            decoration: BoxDecoration(
              color: item['color'] as Color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),

          // تفاصيل الكتاب وموعد الإرجاع
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] as String,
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
                  '${item['author']} • ${item['price']} SYP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                // كبسولة موعد الإرجاع
                GestureDetector(
                  onTap: () async {
                    final newDate = await showReturnDatePickerSheet(
                      context,
                      bookTitle: item['title'] as String,
                    );
                    if (newDate != null) {
                      setState(() {
                        item['returnDate'] = newDate;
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
                        Text(
                          '${t.returnPrefix} ${item['returnDate']}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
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
                  onTap: () {
                    setState(() {
                      if ((item['qty'] as int) > 1) {
                        item['qty'] = (item['qty'] as int) - 1;
                      } else {
                        _cartItems.removeAt(index);
                      }
                    });
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${item['qty']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.darkest,
                    ),
                  ),
                ),
                _buildQtyButton(
                  icon: Icons.add_rounded,
                  onTap: () {
                    setState(() {
                      item['qty'] = (item['qty'] as int) + 1;
                    });
                  },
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
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.darkest,
          ),
        ),
      ],
    );
  }
}
