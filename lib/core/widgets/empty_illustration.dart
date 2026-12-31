import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../theme/app_colors.dart';

enum EmptyKind { cart, orders, search, favorites }

class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({
    super.key,
    required this.kind,
    required this.title,
    this.subtitle,
  });
  final EmptyKind kind;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      EmptyKind.cart => Icons.shopping_basket_outlined,
      EmptyKind.orders => Icons.inventory_2_outlined,
      EmptyKind.search => Icons.search_rounded,
      EmptyKind.favorites => Icons.favorite_border_rounded,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                height: 160,
                width: 160,
                child: Lottie.asset(
                  'asset/lottie/${kind.name}.json',
                  repeat: false,
                  animate: !MediaQuery.disableAnimationsOf(context),
                  errorBuilder: (_, _, _) =>
                      Icon(icon, size: 86, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.dark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.dark, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
