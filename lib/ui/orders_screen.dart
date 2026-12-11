import 'package:flutter/material.dart';
import 'package:library_app/ui/order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // فلاتر الحالة الأربعة كما في التصميم
  final List<String> _filters = ['All', 'Preparing', 'Sent', 'Delivered'];
  int _selectedFilterIndex = 0;

  // قائمة الطلبات (بيانات تجريبية مطابقة للتصميم لحين الربط مع الباك-إند)
  final List _orders = [
    {
      'id': 'ORD-2026-0142',
      'dateAndCount': 'Today 10:02 • 3 books',
      'status': 'Preparing',
      'statusColor': const Color(0xFFEF6C00),
      'statusBg': const Color(0xFFFFF3E0),
      'statusIcon': Icons.circle,
      'price': '7,500 SYP',
      'bookColors': [
        const Color(0xFF7D4A78),
        const Color(0xFF563054),
        const Color(0xFFA56B9F),
      ],
    },
    {
      'id': 'ORD-2026-0131',
      'dateAndCount': 'Dec 3 • 2 books',
      'status': 'Sent',
      'statusColor': const Color(0xFF1976D2),
      'statusBg': const Color(0xFFE3F2FD),
      'statusIcon': Icons.send_rounded,
      'price': '4,500 SYP',
      'bookColors': [const Color(0xFF563054), const Color(0xFFA56B9F)],
    },
    {
      'id': 'ORD-2026-0117',
      'dateAndCount': 'Nov 20 • 2 books',
      'status': 'Delivered',
      'statusColor': const Color(0xFF2E7D32),
      'statusBg': const Color(0xFFE8F5E9),
      'statusIcon': Icons.check_rounded,
      'price': '5,000 SYP',
      'bookColors': [const Color(0xFF3E6B6B), const Color(0xFF7D4A78)],
    },
  ];

  // تصفية الطلبات تلقائياً حسب الكبسولة المختارة
  List get _filteredOrders {
    if (_selectedFilterIndex == 0) return _orders;
    final selectedStatus = _filters[_selectedFilterIndex];
    return _orders.where((order) => order['status'] == selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleOrders = _filteredOrders;

    return Scaffold(
      backgroundColor: const Color(0xFFF2E4F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: Color(0xFF2E1A2E),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. شريط كبسولات التصفية الأفقي
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final bool isSelected = _selectedFilterIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilterIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF2E1A2E).withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      _filters[index],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color:
                            isSelected ? Colors.white : const Color(0xFF563054),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 2. قائمة بطاقات الطلبات
          Expanded(
            child: visibleOrders.isEmpty
                ? const Center(
                    child: Text(
                      'No orders in this category',
                      style: TextStyle(
                        color: Color(0xFF563054),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.separated(
                    // مسافة سفلية 100 حتى لا يغطي الشريط السفلي العائم على آخر بطاقة
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: visibleOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return _buildOrderCard(visibleOrders[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final List<Color> bookColors = order['bookColors'] as List<Color>;

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
          rootNavigator: true,
        ).push(MaterialPageRoute(builder: (_) => const OrderDetailsScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Column(
          children: [
            // الصف العلوي: رقم الطلب والتاريخ + كبسولة الحالة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['id'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E1A2E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order['dateAndCount'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: order['statusBg'] as Color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        order['statusIcon'] as IconData,
                        size: order['status'] == 'Preparing' ? 8 : 13,
                        color: order['statusColor'] as Color,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        order['status'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: order['statusColor'] as Color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Color(0xFFF2E4F3), thickness: 1.5),
            ),

            // الصف السفلي: مصغّرات أغلفة الكتب + السعر وسهم التفاصيل
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: bookColors
                      .map(
                        (color) => Container(
                          width: 24,
                          height: 36,
                          margin: const EdgeInsetsDirectional.only(end: 5),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      )
                      .toList(),
                ),
                Row(
                  children: [
                    Text(
                      order['price'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E1A2E),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
