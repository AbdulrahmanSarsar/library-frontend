import 'package:flutter/material.dart';
import 'package:library_app/ui/checkout_screen.dart';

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
      'color': const Color(0xFF7D4A78),
    },
    {
      'title': 'Men in the Sun',
      'author': 'Ghassan Kanafani',
      'price': 2000,
      'returnDate': 'Dec 27',
      'qty': 1,
      'color': const Color(0xFF563054),
    },
    {
      'title': 'Muqaddimah',
      'author': 'Ibn Khaldun',
      'price': 3000,
      'returnDate': 'Dec 20',
      'qty': 1,
      'color': const Color(0xFFA56B9F),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF2E4F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Borrow Cart',
          style: TextStyle(
            color: Color(0xFF2E1A2E),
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
                '$_totalBooksCount books',
                style: const TextStyle(
                  color: Color(0xFF7D4A78),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _cartItems.isEmpty
          ? const Center(
              child: Text(
                'Your borrow cart is empty',
                style: TextStyle(
                  color: Color(0xFF563054),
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
                      return _buildCartItemCard(item, index);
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
                          color: const Color(0xFF2E1A2E)
                              .withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          label: 'Total copies',
                          value: '$_totalBooksCount',
                        ),
                        const SizedBox(height: 10),
                        _buildSummaryRow(
                          label: 'Earliest return date',
                          value: 'Dec 20',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            color: Color(0xFFF2E4F3),
                            thickness: 1.5,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E1A2E),
                              ),
                            ),
                            Text(
                              '$_totalPrice SYP',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF563054),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 3. زر متابعة لإتمام الطلب
                  Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF563054)
                              .withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(
                              totalBooks: _totalBooksCount,
                              totalPrice: _totalPrice,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Proceed to Checkout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // بطاقة الكتاب الواحد داخل السلة
  Widget _buildCartItemCard(Map<String, dynamic> item, int index) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E1A2E).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                    color: Color(0xFF2E1A2E),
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
                // كبسولة موعد الإرجاع (تفتح لاحقاً الواجهة 09 اختيار الموعد)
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
                      color: const Color(0xFFF2E4F3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: Color(0xFF7D4A78),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Return ${item['returnDate']}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7D4A78),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.edit_rounded,
                          size: 11,
                          color: Color(0xFF7D4A78),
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
              color: const Color(0xFFF2E4F3).withValues(alpha: 0.6),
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
                      color: Color(0xFF2E1A2E),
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
        child: Icon(icon, size: 15, color: const Color(0xFF563054)),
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
            color: Color(0xFF2E1A2E),
          ),
        ),
      ],
    );
  }
}

// دالة استدعاء النافذة المنبثقة (الواجهة 09) فوق الشريط السفلي
Future<String?> showReturnDatePickerSheet(
  BuildContext context, {
  required String bookTitle,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true, // ضروري جداً ليغطي الشريط السفلي العائم
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ReturnDateBottomSheet(bookTitle: bookTitle),
  );
}

class _ReturnDateBottomSheet extends StatefulWidget {
  final String bookTitle;
  const _ReturnDateBottomSheet({required this.bookTitle});

  @override
  State<_ReturnDateBottomSheet> createState() => _ReturnDateBottomSheetState();
}

class _ReturnDateBottomSheetState extends State<_ReturnDateBottomSheet> {
  final List<String> _durations = ['1 Week', '2 Weeks', '3 Weeks', '1 Month'];
  int _selectedDurationIndex = 1; // "أسبوعان" محدد افتراضياً كما في التصميم

  // أيام شهر كانون الأول 2026 (يبدأ الثلاثاء 1 كانون الأول)
  final DateTime _baseDate = DateTime(2026, 12, 6); // اليوم الحالي الافتراضي 6
  int _selectedDay = 20; // اليوم المحدد افتراضياً (أسبوعان من 6 -> 20)

  final List<String> _weekDays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  final List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // تحديث اليوم المختار عند الضغط على إحدى الكبسولات السريعة
  void _selectDuration(int index) {
    setState(() {
      _selectedDurationIndex = index;
      final daysToAdd = (index + 1) * 7; // 7، 14، 21، 28 يوماً
      final targetDate = _baseDate.add(Duration(days: daysToAdd));
      _selectedDay = targetDate.day <= 31 ? targetDate.day : 31;
    });
  }

  String get _formattedSelectedDate {
    return '${_monthNames[11]} $_selectedDay';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. مقبض السحب العلوي
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD2A7C8),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),

          // 2. العنوان مع اسم الكتاب
          Text(
            'Return Date for "${widget.bookTitle}"',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E1A2E),
            ),
          ),
          const SizedBox(height: 16),

          // 3. كبسولات المدة السريعة (أسبوع، أسبوعان، 3 أسابيع، شهر)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: _durations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = _selectedDurationIndex == index;
                return GestureDetector(
                  onTap: () => _selectDuration(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                            )
                          : null,
                      color: isSelected ? null : const Color(0xFFF2E4F3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _durations[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF563054),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // 4. شريط الشهر والأسهم
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: Color(0xFF563054),
                ),
              ),
              const Text(
                'December 2026',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E1A2E),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF563054),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 5. أسماء أيام الأسبوع
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weekDays
                .map(
                  (day) => SizedBox(
                    width: 36,
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black45,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),

          // 6. شبكة أيام الشهر (1 إلى 31)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.1,
            ),
            // إزاحة يومين لأن 1 كانون الأول 2026 يوافق يوم الثلاثاء
            itemCount: 31 + 2,
            itemBuilder: (context, index) {
              if (index < 2) return const SizedBox.shrink();
              final day = index - 1;
              final isPast = day < _baseDate.day;
              final isToday = day == _baseDate.day;
              final isSelected = day == _selectedDay;

              return GestureDetector(
                onTap: isPast
                    ? null
                    : () {
                        setState(() {
                          _selectedDay = day;
                        });
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF7D4A78)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday && !isSelected
                        ? Border.all(color: const Color(0xFF7D4A78), width: 1.5)
                        : null,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected || isToday
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isPast
                          ? Colors.black26
                          : isSelected
                          ? Colors.white
                          : const Color(0xFF2E1A2E),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 7. ملاحظة الحد الأقصى للاستعارة
          const Text(
            'You can select a return date up to Jan 5 (30 days)',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
          const SizedBox(height: 16),

          // 8. زر تأكيد الموعد
          Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF563054).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                // إرجاع التاريخ المختار إلى شاشة السلة وتحديث البطاقة
                Navigator.pop(context, _formattedSelectedDate);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Confirm Date: $_formattedSelectedDate',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
