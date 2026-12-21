import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../basket/data/library_cart.dart';
import '../../orders/data/orders_api.dart';
import '../../orders/ui/order_details.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  final _notes = TextEditingController();
  final Map<int, DateTime> _dates = {};
  bool _sending = false;
  bool _verifyBeforeRetry = false;

  @override
  void dispose() {
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _selectDate(int bookId) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(now.year, now.month, now.day + 1);
    final last = DateTime(now.year, now.month, now.day + 30);
    final date = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate:
          _dates[bookId] ?? DateTime(now.year, now.month, now.day + 14),
    );
    if (mounted && date != null) setState(() => _dates[bookId] = date);
  }

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit() async {
    if (_sending || _verifyBeforeRetry) return;
    final cart = LibraryCart.shared;
    final lines = cart.lines;
    final lat = double.tryParse(_latitude.text.trim());
    final lng = double.tryParse(_longitude.text.trim());
    if (lines.isEmpty ||
        lines.any((line) => !_dates.containsKey(line.book.id)) ||
        _address.text.trim().isEmpty ||
        lat == null ||
        !lat.isFinite ||
        lat.abs() > 90 ||
        lng == null ||
        !lng.isFinite ||
        lng.abs() > 180) {
      _message(
        words(
          context,
          'اختار تاريخ لكل كتاب وكمّل العنوان والإحداثيات الصحيحة.',
          'Choose every return date and enter a valid address and coordinates.',
        ),
      );
      return;
    }
    final language = apiLanguage(context);
    setState(() => _sending = true);
    try {
      final order = await OrdersApi(LibraryApi.shared).place({
        'items': [
          for (final line in lines)
            {
              'book_id': line.book.id,
              'quantity': line.quantity,
              'return_date': DateFormat(
                'yyyy-MM-dd',
                'en',
              ).format(_dates[line.book.id]!),
            },
        ],
        'address_text': _address.text.trim(),
        'latitude': lat,
        'longitude': lng,
        'payment_method': 'cash_on_delivery',
        'notes': _notes.text.trim(),
      }, language);
      cart.clear();
      if (!mounted) return;
      final orderId = order['id'] as int;
      _message(words(context, 'تم استلام الطلب', 'Order received'));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(orderId: orderId),
        ),
      );
    } on ApiFailure catch (error) {
      if (!mounted) return;
      if (error.status >= 500) setState(() => _verifyBeforeRetry = true);
      _message(error.message);
    } on Exception {
      if (!mounted) return;
      setState(() => _verifyBeforeRetry = true);
      _message(
        words(
          context,
          'ما تأكدنا من نتيجة الطلب. راجع طلباتي قبل إعادة الإرسال.',
          'Order outcome is unknown. Check My Orders before retrying.',
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_sending,
    child: Scaffold(
      appBar: AppBar(title: Text(words(context, 'إتمام الطلب', 'Checkout'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final line in LibraryCart.shared.lines)
            ListTile(
              title: Text(line.book.title),
              subtitle: Text(
                _dates[line.book.id] == null
                    ? words(
                        context,
                        'اختار تاريخ الإرجاع',
                        'Choose return date',
                      )
                    : MaterialLocalizations.of(context)
                          .formatMediumDate(_dates[line.book.id]!),
              ),
              trailing: IconButton(
                onPressed: _sending ? null : () => _selectDate(line.book.id),
                icon: const Icon(Icons.event),
              ),
            ),
          TextField(
            controller: _address,
            maxLength: 255,
            enabled: !_sending,
            decoration: InputDecoration(
              labelText: words(context, 'عنوان التوصيل', 'Delivery address'),
            ),
          ),
          TextField(
            controller: _latitude,
            enabled: !_sending,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            decoration: InputDecoration(
              labelText: words(context, 'خط العرض', 'Latitude'),
            ),
          ),
          TextField(
            controller: _longitude,
            enabled: !_sending,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            decoration: InputDecoration(
              labelText: words(context, 'خط الطول', 'Longitude'),
            ),
          ),
          TextField(
            controller: _notes,
            maxLength: 500,
            enabled: !_sending,
            decoration: InputDecoration(
              labelText: words(
                context,
                'ملاحظات (اختياري)',
                'Notes (optional)',
              ),
            ),
          ),
          Text(
            words(
              context,
              'طريقة الدفع: عند الاستلام',
              'Payment: cash on delivery',
            ),
          ),
          if (_verifyBeforeRetry)
            Text(
              words(
                context,
                'راجع طلباتي قبل ما تكرر الطلب.',
                'Check My Orders before sending again.',
              ),
            ),
          FilledButton(
            onPressed: _sending || _verifyBeforeRetry ? null : _submit,
            child: Text(
              _sending
                  ? words(context, 'عم نرسل الطلب…', 'Sending…')
                  : words(context, 'تأكيد الطلب', 'Confirm order'),
            ),
          ),
        ],
      ),
    ),
  );
}
