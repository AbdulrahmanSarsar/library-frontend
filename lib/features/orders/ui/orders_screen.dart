import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/orders/ui/order_details.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // مفاتيح التصفية الثابتة لضمان عمل الفلترة بغض النظر عن لغة العرض
  final List<String> _filterKeys = ['All', 'Preparing', 'Sent', 'Delivered'];
  int _selectedFilterIndex = 0;

  // قائمة الطلبات (بيانات تجريبية مطابقة للتصميم لحين الربط مع الباك-إند)
  final List _orders = [
    {
      'id': 'ORD-2026-0142',
      'dateAndCount': 'Today 10:02 • 3 books',
      'status': 'Preparing',
      'statusColor': AppColors.preparing,
      'statusBg': AppColors.preparingBg,
      'statusIcon': Icons.circle,
      'price': '7,500 SYP',
      'bookColors': [AppColors.primary, AppColors.dark, AppColors.mid],
    },
    {
      'id': 'ORD-2026-0131',
      'dateAndCount': 'Dec 3 • 2 books',
      'status': 'Sent',
      'statusColor': AppColors.sent,
      'statusBg': AppColors.sentBg,
      'statusIcon': Icons.send_rounded,
      'price': '4,500 SYP',
      'bookColors': [AppColors.dark, AppColors.mid],
    },
    {
      'id': 'ORD-2026-0117',
      'dateAndCount': 'Nov 20 • 2 books',
      'status': 'Delivered',
      'statusColor': AppColors.delivered,
      'statusBg': AppColors.deliveredBg,
      'statusIcon': Icons.check_rounded,
      'price': '5,000 SYP',
      'bookColors': [AppColors.coverTeal, AppColors.primary],
    },
  ];

  // تصفية الطلبات تلقائياً حسب الكبسولة المختارة
  List get _filteredOrders {
    if (_selectedFilterIndex == 0) return _orders;
    final selectedStatus = _filterKeys[_selectedFilterIndex];
    return _orders.where((order) => order['status'] == selectedStatus).toList();
  }

  String _localizedStatus(String statusKey, AppLocalizations t) {
    switch (statusKey) {
      case 'Preparing':
        return t.statusPreparing;
      case 'Sent':
        return t.statusSent;
      case 'Delivered':
        return t.statusDelivered;
      default:
        return t.statusAll;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final visibleOrders = _filteredOrders;
    final List<String> filterLabels = [
      t.statusAll,
      t.statusPreparing,
      t.statusSent,
      t.statusDelivered,
    ];

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          t.myOrders,
          style: const TextStyle(
            color: AppColors.darkest,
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
              itemCount: filterLabels.length,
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
                      filterLabels[index],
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
          ),
          const SizedBox(height: 16),

          // 2. قائمة بطاقات الطلبات
          Expanded(
            child: visibleOrders.isEmpty
                ? Center(
                    child: Text(
                      t.noOrdersInCategory,
                      style: const TextStyle(
                        color: AppColors.dark,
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
                      return _buildOrderCard(visibleOrders[index], t);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order, AppLocalizations t) {
    final List<Color> bookColors = order['bookColors'] as List<Color>;
    final String statusKey = order['status'] as String;

    return PremiumCard(
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: order['id'] as String),
          ),
        );
      },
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
                      color: AppColors.darkest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order['dateAndCount'] as String,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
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
                      size: statusKey == 'Preparing' ? 8 : 13,
                      color: order['statusColor'] as Color,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _localizedStatus(statusKey, t),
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
            child: Divider(color: AppColors.lightest, thickness: 1.5),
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
                      color: AppColors.darkest,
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
    );
  }
}
