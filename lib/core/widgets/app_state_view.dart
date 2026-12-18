import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';

class AppStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? retryText;
  final VoidCallback? onRetry;
  final Color iconColor;

  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.retryText,
    this.onRetry,
    this.iconColor = AppColors.primary,
  });

  /// 1. حالة القائمة الفارغة (Empty) — مربوطة تلقائياً بالترجمة
  factory AppStateView.empty(
    BuildContext context, {
    String? title,
    String? subtitle,
    IconData icon = Icons.inbox_rounded,
  }) {
    final t = AppLocalizations.of(context)!;
    return AppStateView(
      icon: icon,
      title: title ?? t.emptyBooksTitle,
      subtitle: subtitle ?? t.emptyBooksSubtitle,
      iconColor: AppColors.primary,
    );
  }

  /// 2. حالة انقطاع الإنترنت (Offline) — مربوطة تلقائياً بالترجمة
  factory AppStateView.offline(
    BuildContext context, {
    required VoidCallback onRetry,
  }) {
    final t = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.wifi_off_rounded,
      title: t.noInternetTitle,
      subtitle: t.noInternetSubtitle,
      retryText: t.retry,
      onRetry: onRetry,
      iconColor: AppColors.dark,
    );
  }

  /// 3. حالة خطأ السيرفر أو خطأ عام (Error) — مربوطة تلقائياً بالترجمة
  factory AppStateView.error(
    BuildContext context, {
    String? subtitle,
    required VoidCallback onRetry,
  }) {
    final t = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.error_outline_rounded,
      title: t.serverErrorTitle,
      subtitle: subtitle ?? t.serverErrorSubtitle,
      retryText: t.retry,
      onRetry: onRetry,
      iconColor: AppColors.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.black54,
              ),
            ),
            if (onRetry != null && retryText != null) ...[
              const SizedBox(height: 22),
              SizedBox(
                width: 190,
                child: PremiumButton(
                  text: retryText!,
                  icon: Icons.refresh_rounded,
                  onTap: onRetry!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
