import 'package:library_app/core/widgets/api_content.dart';
import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/router/main_layout.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final String? earliestReturnDate;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.earliestReturnDate,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // 1. دائرة التأكيد المتدرجة مع الهالة الخارجية
              Container(
                width: 110,
                height: 110,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.mid.withValues(alpha: 0.18),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.mid, AppColors.dark],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 2. العنوان والنص التوضيحي
              Text(
                t.orderSentSuccess,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                words(
                  context,
                  'طلبك قيد التحضير. تابع حالته من طلباتي.',
                  'Your order is being prepared. Follow it in My Orders.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 28),

              // 3. بطاقة تفاصيل الطلب
              PremiumCard(
                child: Column(
                  children: [
                    // الصف العلوي: رقم الطلب + كبسولة الحالة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            orderId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.preparingBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 8,
                                color: AppColors.preparing,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                t.statusPreparing,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.preparing,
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
                    // الصف السفلي: مصغّرات الكتب + أول موعد إرجاع
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // مصغّرات أغلفة الكتب الثلاثة المتلاصقة
                        Row(
                          children: [
                            _buildMiniBookSpine(AppColors.primary),
                            const SizedBox(width: 4),
                            _buildMiniBookSpine(AppColors.dark),
                            const SizedBox(width: 4),
                            _buildMiniBookSpine(AppColors.mid),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                earliestReturnDate == null
                                    ? words(context, 'شراء', 'Purchase')
                                    : t.earliestReturnDate,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                earliestReturnDate ??
                                    words(
                                      context,
                                      'بلا موعد إرجاع',
                                      'No return date',
                                    ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 3),

              // 4. زر متابعة الطلب
              PremiumButton(
                text: t.trackOrder,
                onTap: () {
                  // الانتقال إلى MainLayout مع فتح تبويب "طلباتي" (index: 3)
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const MainLayout(initialIndex: 3),
                    ),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 10),

              // 5. زر العودة للرئيسية
              TextButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const MainLayout(initialIndex: 0),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  t.backToHome,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBookSpine(Color color) {
    return Container(
      width: 24,
      height: 36,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
