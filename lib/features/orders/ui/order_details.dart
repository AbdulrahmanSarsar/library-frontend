import 'package:flutter/material.dart';
import 'package:library_app/features/catalog/ui/widget/catalog_book_cover.dart';

import '../../../core/network/library_api.dart';
import '../../../core/network/transaction_type.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../data/orders_api.dart';

import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, this.orderId, this.api});
  final OrdersApi? api;
  final int? orderId;
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _confirming = false;
  bool _cancelling = false;

  Future<void> _confirm(VoidCallback reload, AppLocalizations t) async {
    if (_confirming || _cancelling) return;
    setState(() => _confirming = true);
    try {
      await (widget.api ?? OrdersApi(LibraryApi.shared)).confirm(
        widget.orderId!,
        apiLanguage(context),
      );
      if (mounted) {
        reload();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.orderReceiptConfirmed),
            backgroundColor: AppColors.dark,
          ),
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiFailure
                  ? error.message
                  : words(
                      context,
                      'تعذر تأكيد الاستلام',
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

  Future<void> _cancel(VoidCallback reload) async {
    if (_cancelling || _confirming || widget.orderId == null) return;
    final language = apiLanguage(context);
    setState(() => _cancelling = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(words(dialogContext, 'إلغاء الطلب', 'Cancel order')),
          content: Text(
            words(
              dialogContext,
              'هل تريد إلغاء هذا الطلب؟ لا يمكنك التراجع عن الإلغاء.',
              'Cancel this order? This cannot be undone.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(words(dialogContext, 'تراجع', 'Keep order')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                words(dialogContext, 'تأكيد الإلغاء', 'Confirm cancellation'),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await (widget.api ?? OrdersApi(LibraryApi.shared)).cancel(
        widget.orderId!,
        language,
      );
      if (!mounted) return;
      reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.dark,
          content: Text(words(context, 'تم إلغاء الطلب', 'Order cancelled')),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiFailure && error.message.isNotEmpty
                ? error.message
                : words(
                    context,
                    'تعذّر تأكيد الإلغاء، راجع حالة الطلب.',
                    'Could not confirm cancellation. Check the order status.',
                  ),
          ),
        ),
      );
      reload();
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  String _date(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '—';
    final locale = MaterialLocalizations.of(context);
    return '${locale.formatShortDate(date)} • ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (widget.orderId == null) {
      return _scaffold(t, null, () {});
    }
    return ApiContent<OrderJson>(
      load: (language) => (widget.api ?? OrdersApi(LibraryApi.shared)).details(
        widget.orderId!,
        language,
      ),
      loading: Scaffold(
        backgroundColor: AppColors.lightest,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(words(context, 'تفاصيل الطلب', 'Order details')),
        ),
        body: const OrderDetailsSkeleton(),
      ),
      builder: (_, order, reload) => _scaffold(t, order, reload),
    );
  }

  Widget _scaffold(AppLocalizations t, OrderJson? order, VoidCallback reload) {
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
          order?['code'] as String? ??
              words(context, 'تفاصيل الطلب', 'Order details'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: order == null
          ? Center(
              child: Text(
                words(
                  context,
                  'افتح الطلب من طلباتي.',
                  'Open the order from My Orders.',
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  _buildStatusCard(t, order),
                  const SizedBox(height: 14),
                  _buildTimelineCard(t, order),
                  if (order['shipping'] is Map) ...[
                    const SizedBox(height: 14),
                    _buildShippingCard(order['shipping'] as Map),
                  ],
                  const SizedBox(height: 14),
                  _buildBooksCard(t, order),
                  const SizedBox(height: 22),
                  if (order['can_confirm_receipt'] == true)
                    PremiumButton(
                      text: t.confirmReceipt,
                      icon: Icons.check_rounded,
                      onTap: () => _confirm(reload, t),
                    ),
                  if (canCancelOrder(order))
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _cancelling || _confirming
                            ? null
                            : () => _cancel(reload),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.25),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(Icons.cancel_outlined),
                        label: Text(
                          words(context, 'إلغاء الطلب', 'Cancel order'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard(AppLocalizations t, OrderJson order) {
    final status = order['status'] as OrderJson;
    final timeline = (order['timeline'] as List<dynamic>? ?? [])
        .cast<OrderJson>();
    final matches = timeline.where((row) => row['status'] == status['value']);
    final statusColor = switch (status['value']) {
      'sent' => AppColors.sent,
      'received' => AppColors.delivered,
      'cancelled' => AppColors.error,
      _ => AppColors.preparing,
    };
    final statusBg = switch (status['value']) {
      'sent' => AppColors.sentBg,
      'received' => AppColors.deliveredBg,
      'cancelled' => AppColors.error.withValues(alpha: 0.1),
      _ => AppColors.preparingBg,
    };
    final statusIcon = switch (status['value']) {
      'sent' => Icons.send_rounded,
      'received' => Icons.check_rounded,
      'cancelled' => Icons.cancel_rounded,
      _ => Icons.circle,
    };
    final payment = order['payment_status'] as OrderJson;
    final paid = payment['value'] == 'paid';
    final paymentColor = paid ? AppColors.delivered : AppColors.error;
    Widget row({
      required String title,
      required String value,
      required String label,
      required IconData icon,
      required Color color,
      required Color background,
    }) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.darkest,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13, color: color),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return PremiumCard(
      child: Column(
        children: [
          row(
            title: t.orderStatus,
            value: _date(matches.lastOrNull?['at'] ?? order['created_at']),
            label: status['label'] as String,
            icon: statusIcon,
            color: statusColor,
            background: statusBg,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.lightest, thickness: 1.5),
          ),
          row(
            title: t.payment,
            value: (order['payment_method'] as OrderJson)['label'] as String,
            label: payment['label'] as String,
            icon: paid ? Icons.check_rounded : Icons.error_rounded,
            color: paymentColor,
            background: paymentColor.withValues(alpha: 0.10),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(AppLocalizations t, OrderJson order) {
    final timeline = (order['timeline'] as List<dynamic>? ?? [])
        .cast<OrderJson>();
    (String, String, bool, bool) milestone(String status, String label) {
      final entry = timeline.where((row) => row['status'] == status).lastOrNull;
      final at = entry?['at'];
      return (
        label,
        at != null ? _date(at) : '—',
        entry != null,
        entry != null,
      );
    }

    final steps = [
      (t.orderReceived, _date(order['created_at']), true, true),
      milestone('preparing', t.statusPreparing),
      if ((order['status'] as Map?)?['value'] == 'cancelled')
        milestone('cancelled', words(context, 'تم الإلغاء', 'Cancelled'))
      else ...[
        milestone('sent', t.statusShipped),
        milestone('received', t.statusDelivered),
      ],
    ];

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.orderTimeline,
            style: const TextStyle(
              color: AppColors.darkest,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(steps.length, (index) {
            final step = steps[index];
            final isLast = index == steps.length - 1;
            final bool isActive = step.$3;
            final bool isFilled = step.$4;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFilled ? AppColors.primary : Colors.white,
                        border: Border.all(
                          color: isActive ? AppColors.primary : AppColors.light,
                          width: isActive ? 2.5 : 1.5,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 30,
                        color: isFilled
                            ? AppColors.primary.withValues(alpha: 0.45)
                            : AppColors.lightest,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.$1,
                          style: TextStyle(
                            color: isActive
                                ? AppColors.darkest
                                : Colors.black45,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.$2,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildShippingCard(Map shipping) {
    final carrier = shipping['carrier']?.toString().trim() ?? '';
    final tracking = shipping['tracking_number']?.toString().trim() ?? '';
    final status = shipping['status']?.toString().trim() ?? '';
    if (carrier.isEmpty && tracking.isEmpty && status.isEmpty) {
      return const SizedBox.shrink();
    }
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            words(context, 'الشحن والتتبع', 'Shipping and tracking'),
            style: const TextStyle(
              color: AppColors.darkest,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          if (carrier.isNotEmpty)
            Text(
              '${words(context, "شركة الشحن", "Carrier")}: ${carrier == "babel" ? "Babel Express" : carrier}',
            ),
          if (tracking.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(words(context, 'رقم التتبع', 'Tracking number')),
            SelectableText(tracking, textDirection: TextDirection.ltr),
          ],
          if (status.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('${words(context, "حالة الشحن", "Shipment status")}: $status'),
          ],
        ],
      ),
    );
  }

  Widget _buildBooksCard(AppLocalizations t, OrderJson order) {
    final items = (order['items'] as List<dynamic>? ?? []).cast<OrderJson>();
    final orderBooks = [
      for (final row in items)
        (
          (row['book'] as OrderJson?)?['title']?.toString() ??
              words(context, 'كتاب', 'Book'),
          [
            isSaleItem(row)
                ? words(context, 'شراء', 'Purchase')
                : words(context, 'استعارة', 'Rental'),
            if ((order['status'] as Map?)?['value'] == 'cancelled')
              words(context, 'تم إلغاء الطلب', 'Order cancelled')
            else if (isSaleItem(row))
              words(context, 'بلا موعد إرجاع', 'No return date')
            else if (row['returned_at'] != null)
              words(context, 'تم الإرجاع', 'Returned')
            else if (row['return_date'] != null)
              t.returnBy(row['return_date'].toString()),
          ].join(' • '),
          AppColors.dark,
          (row['book'] as OrderJson?)?['id'] as int?,
          (row['book'] as OrderJson?)?['cover_url'] as String?,
        ),
    ];

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.booksItemsCount(orderBooks.length),
            style: const TextStyle(
              color: AppColors.darkest,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          ...orderBooks.map((book) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.lightest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 46,
                    decoration: BoxDecoration(
                      color: book.$3,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CatalogBookCover(
                      bookId: book.$4,
                      title: book.$1,
                      coverUrl: book.$5,
                      placeholder: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.$1,
                          style: const TextStyle(
                            color: AppColors.darkest,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          book.$2,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
