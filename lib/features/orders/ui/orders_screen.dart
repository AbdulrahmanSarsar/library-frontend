import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../data/orders_api.dart';
import 'order_details.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _page = 1;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(words(context, 'طلباتي', 'My Orders'))),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        ApiContent<({List<OrderJson> orders, int lastPage})>(
          key: ValueKey(_page),
          load: (language) =>
              OrdersApi(LibraryApi.shared).list(language, _page),
          loading: const ListCardsSkeleton(),
          builder: (context, result, reload) => Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  onPressed: reload,
                  icon: const Icon(Icons.refresh),
                  tooltip: words(context, 'تحديث', 'Refresh'),
                ),
              ),
              if (result.orders.isEmpty)
                AppStateView.empty(
                  context,
                  title: words(context, 'ما في طلبات', 'No orders'),
                  subtitle: words(
                    context,
                    'طلباتك رح تظهر هون.',
                    'Your orders will appear here.',
                  ),
                ),
              for (final order in result.orders)
                ListTile(
                  title: Text(order['code'].toString()),
                  subtitle: Text(
                    (order['status'] as OrderJson)['label'].toString(),
                  ),
                  trailing: Text('${order['total_price']} SYP'),
                  onTap: () async {
                    await Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OrderDetailsScreen(orderId: order['id'] as int),
                      ),
                    );
                    if (context.mounted) reload();
                  },
                ),
              if (_page > 1 || result.lastPage > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                      child: Text(words(context, 'السابق', 'Previous')),
                    ),
                    Text('$_page / ${result.lastPage}'),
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
      ],
    ),
  );
}
