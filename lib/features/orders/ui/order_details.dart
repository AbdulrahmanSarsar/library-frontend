import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../data/orders_api.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, this.orderId});
  final int? orderId;
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _confirming = false;
  Future<void> _confirm(VoidCallback reload) async {
    if (_confirming) return;
    setState(() => _confirming = true);
    try {
      await OrdersApi(LibraryApi.shared)
          .confirm(widget.orderId!, apiLanguage(context));
      if (mounted) reload();
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ApiFailure
                  ? e.message
                  : words(
                      context,
                      'تعذّر تأكيد الاستلام',
                      'Could not confirm receipt',
                    ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(words(context, 'تفاصيل الطلب', 'Order details')),
    ),
    body: widget.orderId == null
        ? Center(
            child: Text(
              words(
                context,
                'افتح الطلب من طلباتي.',
                'Open the order from My Orders.',
              ),
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ApiContent<OrderJson>(
                key: ValueKey(widget.orderId),
                load: (language) =>
                    OrdersApi(LibraryApi.shared)
                        .details(widget.orderId!, language),
                loading: const ListCardsSkeleton(),
                builder: (context, order, reload) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      order['code'].toString(),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text((order['status'] as OrderJson)['label'].toString()),
                    Text(
                      (order['payment_status'] as OrderJson)['label']
                          .toString(),
                    ),
                    Text('${order['total_price']} SYP'),
                    for (final row
                        in (order['items'] as List<dynamic>? ?? [])
                            .cast<OrderJson>())
                      ListTile(
                        title: Text(
                          (row['book'] as OrderJson?)?['title']?.toString() ??
                              words(context, 'كتاب', 'Book'),
                        ),
                        subtitle: Text(
                          '${row['quantity']} × ${row['unit_price']} SYP • ${row['return_date'] ?? ''}',
                        ),
                      ),
                    if (order['can_confirm_receipt'] == true)
                      FilledButton(
                        onPressed: _confirming ? null : () => _confirm(reload),
                        child: Text(
                          words(context, 'تأكيد الاستلام', 'Confirm receipt'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
  );
}
