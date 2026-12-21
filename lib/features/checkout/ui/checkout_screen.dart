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

class CheckoutScreen extends StatefulWidget {
  final int totalBooks;
  final num totalPrice;
  final Map<int, String> dates;

  const CheckoutScreen({
    super.key,
    required this.totalBooks,
    required this.totalPrice,
    required this.dates,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  String _deliveryAddress = '';
  double? _lat;
  double? _lng;
  bool _sending = false;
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
      final account = await LibraryApi.shared.me(language);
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
      // The original Change button remains available for manual entry.
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editAddress() async {
    _address.text = _deliveryAddress;
    _latitude.text = _lat?.toString() ?? '';
    _longitude.text = _lng?.toString() ?? '';
    _editingAddress = true;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(words(context, 'موقع التسليم', 'Delivery location')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _address,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: words(context, 'العنوان', 'Address'),
                ),
              ),
              TextField(
                controller: _latitude,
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
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: words(context, 'خط الطول', 'Longitude'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(words(context, 'إلغاء', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(words(context, 'حفظ', 'Save')),
          ),
        ],
      ),
    );
    _editingAddress = false;
    if (!mounted || saved != true) return;
    final lat = double.tryParse(_latitude.text.trim());
    final lng = double.tryParse(_longitude.text.trim());
    if (_address.text.trim().isEmpty ||
        lat == null ||
        !lat.isFinite ||
        lat.abs() > 90 ||
        lng == null ||
        !lng.isFinite ||
        lng.abs() > 180) {
      _message(
        words(
          context,
          'أدخل العنوان والإحداثيات بشكل صحيح.',
          'Enter a valid address and coordinates.',
        ),
      );
      return;
    }
    setState(() {
      _deliveryAddress = _address.text.trim();
      _lat = lat;
      _lng = lng;
    });
  }

  Future<void> _confirm() async {
    if (_sending || _verifyBeforeRetry) return;
    final cart = LibraryCart.shared;
    final lines = cart.lines;
    final language = apiLanguage(context);
    final dates = [for (final line in lines) widget.dates[line.book.id]];
    if (lines.isEmpty || dates.any((date) => date == null)) {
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
      final result = await OrdersApi(LibraryApi.shared).place({
        'items': [
          for (final line in lines)
            {
              'book_id': line.book.id,
              'quantity': line.quantity,
              'return_date': widget.dates[line.book.id]!,
            },
        ],
        'address_text': _deliveryAddress,
        'latitude': _lat,
        'longitude': _lng,
        'payment_method': 'cash_on_delivery',
      }, language);
      final code = result['code'] as String;
      final sorted = dates.cast<String>()..sort();
      cart.clear();
      if (!mounted) return;
      final earliest = MaterialLocalizations.of(context)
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
  void dispose() {
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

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
                    Container(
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
                              color: AppColors.primary.withValues(alpha: 0.15),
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
                                          'العنوان والإحداثيات مطلوبة',
                                          'Address and coordinates required',
                                        )
                                      : words(
                                          context,
                                          'عنوان التوصيل المُدخل',
                                          'Entered delivery address',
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
                  'غير متاحة حالياً',
                  'Currently unavailable',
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
                  'غير متاحة حالياً',
                  'Currently unavailable',
                ),
              ),

              const SizedBox(height: 22),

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
    final bool isSelected = index == 0;

    return PremiumCard(
      onTap: index == 0 ? () {} : null,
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
