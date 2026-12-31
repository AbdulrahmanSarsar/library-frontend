import 'package:flutter/material.dart';

import '../../../core/network/endpoints.dart';
import '../../../core/network/library_api.dart';
import '../../../core/network/transaction_type.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../../../core/widgets/empty_illustration.dart';
import '../data/orders_api.dart';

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
  static const _filterKeys = ['', 'preparing', 'sent', 'received', 'cancelled'];
  int _selectedFilterIndex = 0;
  int _page = 1;

  Future<({List<OrderJson> orders, int lastPage})> _load(
    String language,
  ) async {
    final payload = await LibraryApi.shared.request(
      'GET',
      Endpoints.orders,
      language,
      authenticated: true,
      query: {
        'page': '$_page',
        if (_selectedFilterIndex != 0)
          'status': _filterKeys[_selectedFilterIndex],
      },
    );
    return (
      orders: (payload['data'] as List<dynamic>).cast<OrderJson>(),
      lastPage: (payload['meta'] as OrderJson)['last_page'] as int,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final List<String> filterLabels = [
      t.statusAll,
      t.statusPreparing,
      t.statusSent,
      t.statusDelivered,
      words(context, 'ملغى', 'Cancelled'),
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
                  onTap: () => setState(() {
                    _selectedFilterIndex = index;
                    _page = 1;
                  }),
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
            child: ApiContent<({List<OrderJson> orders, int lastPage})>(
              key: ValueKey((_selectedFilterIndex, _page)),
              load: _load,
              loading: const OrdersCardsSkeleton(),
              builder: (context, result, reload) => RefreshIndicator(
                onRefresh: () async {
                  reload();
                },
                child: result.orders.isEmpty && _page == 1
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          EmptyIllustration(
                            kind: EmptyKind.orders,
                            title: t.noOrdersInCategory,
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        // مسافة سفلية 100 حتى لا يغطي الشريط السفلي العائم على آخر بطاقة
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount:
                            result.orders.length +
                            (_page > 1 || _page < result.lastPage ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          if (index == result.orders.length) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: _page > 1
                                      ? () => setState(() => _page--)
                                      : null,
                                  child: Text(
                                    words(context, 'السابق', 'Previous'),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _page < result.lastPage
                                      ? () => setState(() => _page++)
                                      : null,
                                  child: Text(words(context, 'التالي', 'Next')),
                                ),
                              ],
                            );
                          }
                          return _buildOrderCard(
                            result.orders[index],
                            t,
                            reload,
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(
    OrderJson order,
    AppLocalizations t,
    VoidCallback reload,
  ) {
    final items = (order['items'] as List<dynamic>? ?? []).cast<OrderJson>();
    final bookColors = List.generate(
      items.length.clamp(0, 5).toInt(),
      (i) => [AppColors.primary, AppColors.dark, AppColors.mid][i % 3],
    );
    final status = order['status'] as OrderJson;
    final statusKey = status['value'] as String;
    final statusColor = switch (statusKey) {
      'sent' => AppColors.sent,
      'received' => AppColors.delivered,
      'cancelled' => AppColors.error,
      _ => AppColors.preparing,
    };
    final statusBg = switch (statusKey) {
      'sent' => AppColors.sentBg,
      'received' => AppColors.deliveredBg,
      'cancelled' => AppColors.error.withValues(alpha: 0.1),
      _ => AppColors.preparingBg,
    };
    final statusIcon = switch (statusKey) {
      'sent' => Icons.send_rounded,
      'received' => Icons.check_rounded,
      'cancelled' => Icons.cancel_rounded,
      _ => Icons.circle,
    };
    final hasPurchase = items.any(isSaleItem);
    final hasRental = items.any((item) => !isSaleItem(item));
    final type = hasPurchase && hasRental
        ? words(context, 'شراء واستعارة', 'Purchase and rental')
        : hasPurchase
        ? words(context, 'شراء', 'Purchase')
        : hasRental
        ? words(context, 'استعارة', 'Rental')
        : null;
    final created = DateTime.tryParse(order['created_at'] as String? ?? '');
    final label = [
      if (created != null)
        MaterialLocalizations.of(context).formatShortDate(created.toLocal()),
      t.booksItemsCount(
        items.fold<int>(
          0,
          (sum, item) => sum + (item['quantity'] as int? ?? 0),
        ),
      ),
    ].join(' • ');
    return PremiumCard(
      onTap: () async {
        final page = _page;
        final filter = _selectedFilterIndex;
        await Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: order['id'] as int),
          ),
        );
        if (mounted && page == _page && filter == _selectedFilterIndex) {
          reload();
        }
      },
      child: Column(
        children: [
          // الصف العلوي: رقم الطلب والتاريخ + كبسولة الحالة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['code'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    if (type != null)
                      Text(
                        type,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      statusIcon,
                      size: statusKey == 'preparing' ? 8 : 13,
                      color: statusColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      status['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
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
                    "${order['total_price']} SYP",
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
