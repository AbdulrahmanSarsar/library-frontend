import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../basket/data/library_cart.dart';
import '../../orders/data/orders_api.dart';

import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/checkout/ui/order_success_screen.dart';

import 'delivery_location_picker.dart';

class CheckoutScreen extends StatefulWidget {
  final int totalBooks;
  final num totalPrice;
  final Map<int, String> dates;
  final Widget Function(DeliveryLocation?)? locationPickerBuilder;
  final LibraryApi? api;

  const CheckoutScreen({
    super.key,
    required this.totalBooks,
    required this.totalPrice,
    required this.dates,
    this.locationPickerBuilder,
    this.api,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _deliveryAddress = '';
  double? _lat;
  double? _lng;
  bool _sending = false;
  int _paymentIndex = 0;

  static const _paymentMethods = ['cash_on_delivery', 'card', 'e_wallet'];
  bool _verifyBeforeRetry = false;

  bool _loadedAddress = false;
  bool _editingAddress = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedAddress) return;
    _loadedAddress = true;
    _loadSavedAddress(apiLanguage(context));
  }

  Future<void> _loadSavedAddress(String language) async {
    try {
      final account = await (widget.api ?? LibraryApi.shared).me(language);
      final saved = account['address'] as Map<String, dynamic>?;
      if (!mounted ||
          _editingAddress ||
          _deliveryAddress.isNotEmpty ||
          saved == null) {
        return;
      }
      final address = saved['address_text'] as String?;
      final lat = (saved['latitude'] as num?)?.toDouble();
      final lng = (saved['longitude'] as num?)?.toDouble();
      if (address == null ||
          address.trim().isEmpty ||
          lat == null ||
          !lat.isFinite ||
          lat.abs() > 90 ||
          lng == null ||
          !lng.isFinite ||
          lng.abs() > 180) {
        return;
      }
      setState(() {
        _deliveryAddress = address;
        _lat = lat;
        _lng = lng;
      });
    } on Exception {
      // The original Change button remains available to choose a map point.
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editAddress() async {
    if (_sending || _editingAddress) return;
    _editingAddress = true;
    final previous = _lat == null || _lng == null
        ? null
        : DeliveryLocation(
            address: _deliveryAddress,
            latitude: _lat!,
            longitude: _lng!,
          );
    final selected = await Navigator.of(context).push<DeliveryLocation>(
      MaterialPageRoute(
        builder: (_) =>
            widget.locationPickerBuilder?.call(previous) ??
            DeliveryLocationPicker(initialLocation: previous),
      ),
    );
    _editingAddress = false;
    if (!mounted || selected == null) return;
    setState(() {
      _deliveryAddress = selected.address;
      _lat = selected.latitude;
      _lng = selected.longitude;
    });
  }

  Future<void> _confirm() async {
    if (_sending || _verifyBeforeRetry) return;
    final cart = LibraryCart.shared;
    final lines = cart.lines;
    final language = apiLanguage(context);
    final items = buildOrderItems(lines, widget.dates);
    if (items == null) {
      _message(
        words(
          context,
          'راجع السلة ومواعيد الإرجاع.',
          'Check the cart and the return dates.',
        ),
      );
      return;
    }
    if (_deliveryAddress.isEmpty || _lat == null || _lng == null) {
      await _editAddress();
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await OrdersApi(widget.api ?? LibraryApi.shared).place({
        'items': items,
        'address_text': _deliveryAddress,
        'latitude': _lat,
        'longitude': _lng,
        'payment_method': _paymentMethods[_paymentIndex],
      }, language);
      final code = result['code'] as String;
      final sorted =
          items.map((item) => item['return_date']).whereType<String>().toList()
            ..sort();
      cart.clear();
      if (!mounted) return;
      final earliest = sorted.isEmpty
          ? null
          : MaterialLocalizations.of(context)
                .formatMediumDate(DateTime.parse(sorted.first));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              OrderSuccessScreen(orderId: code, earliestReturnDate: earliest),
        ),
      );
    } on ApiFailure catch (error) {
      if (!mounted) return;
      if (error.status >= 500) {
        setState(() => _verifyBeforeRetry = true);
        _message(
          words(
            context,
            'ما تأكدت النتيجة. راجع طلباتي قبل إعادة الإرسال.',
            'Check My Orders before retrying.',
          ),
        );
      } else {
        _message(error.message);
      }
    } on Exception {
      if (!mounted) return;
      setState(() => _verifyBeforeRetry = true);
      _message(
        words(
          context,
          'ما تأكدت النتيجة. راجع طلباتي قبل إعادة الإرسال.',
          'Check My Orders before retrying.',
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lines = LibraryCart.shared.lines;
    final sales = lines
        .where((line) => line.book.isSale)
        .fold<int>(0, (count, line) => count + line.quantity);
    final rentals = lines
        .where((line) => !line.book.isSale)
        .fold<int>(0, (count, line) => count + line.quantity);

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: AppColors.lightest,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
                onPressed: _sending ? null : () => Navigator.pop(context),
              ),
            ),
          ),
          title: Text(
            t.checkout,
            style: const TextStyle(
              color: AppColors.darkest,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. قسم موقع التسليم
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      t.deliveryLocation,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkest,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _sending ? null : _editAddress,
                    child: Text(
                      t.change,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              PremiumCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // معاينة الخريطة المصغرة
                    GestureDetector(
                      onTap: _sending ? null : _editAddress,
                      child: Container(
                        height: 110,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.mapBackground,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // خطوط تزيينية تحاكي الخريطة
                            Positioned.fill(
                              child: CustomPaint(painter: _MapGridPainter()),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.15,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.primary,
                                size: 32,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.lightest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _deliveryAddress.isEmpty
                                      ? words(
                                          context,
                                          'أضف عنوان التسليم',
                                          'Add a delivery address',
                                        )
                                      : _deliveryAddress,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkest,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _deliveryAddress.isEmpty
                                      ? words(
                                          context,
                                          'اختَر موقع التسليم على الخريطة',
                                          'Choose a delivery point on the map',
                                        )
                                      : words(
                                          context,
                                          'تم اختيار موقع التسليم على الخريطة',
                                          'Delivery point selected on map',
                                        ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 2. قسم طريقة الدفع
              Text(
                t.paymentMethod,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 10),

              // الخيار 0: نقداً عند التسليم
              _buildPaymentOptionCard(
                index: 0,
                icon: Icons.payments_outlined,
                title: t.cashOnDelivery,
                subtitle: t.cashOnDeliverySub,
              ),
              const SizedBox(height: 10),

              // الخيار 1: بطاقة مصرفية (مع حقول الإدخال عند التحديد)
              _buildPaymentOptionCard(
                index: 1,
                icon: Icons.credit_card_rounded,
                title: t.bankCard,
                subtitle: words(
                  context,
                  'محاكاة دفع فقط، دون خصم فعلي. تؤكد الإدارة الدفع.',
                  'Simulated payment only. No charge; admin confirmation.',
                ),
              ),
              const SizedBox(height: 10),

              // الخيار 2: محفظة إلكترونية
              _buildPaymentOptionCard(
                index: 2,
                icon: Icons.account_balance_wallet_outlined,
                title: t.eWallet,
                subtitle: words(
                  context,
                  'محاكاة دفع فقط، دون خصم فعلي. تؤكد الإدارة الدفع.',
                  'Simulated payment only. No charge; admin confirmation.',
                ),
              ),

              const SizedBox(height: 22),

              // Mixed-order summary records sale and rental copies separately.
              if (sales > 0) ...[
                Text(
                  words(
                    context,
                    'شراء: $sales نسخة • استعارة: $rentals نسخة',
                    'Purchase: $sales • Rental: $rentals',
                  ),
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              // 3. شريط المجموع النهائي
              PremiumCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        t.totalBooksLabel(widget.totalBooks),
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '${widget.totalPrice} SYP',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 4. زر تأكيد الطلب
              PremiumButton(
                text: _sending
                    ? words(context, 'جارٍ الإرسال…', 'Sending…')
                    : t.confirmOrder,
                icon: Icons.check_rounded,
                onTap: _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOptionCard({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final bool isSelected = index == _paymentIndex;

    return PremiumCard(
      onTap: _sending || _verifyBeforeRetry
          ? null
          : () => setState(() => _paymentIndex = index),
      padding: const EdgeInsets.all(14),
      radius: 22,
      side: BorderSide(
        color: isSelected ? AppColors.primary : Colors.transparent,
        width: 1.5,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.lightest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected ? AppColors.primary : Colors.black26,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 6;
    canvas.drawLine(
      Offset(0, size.height * 0.4),
      Offset(size.width, size.height * 0.6),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.35, 0),
      Offset(size.width * 0.45, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
