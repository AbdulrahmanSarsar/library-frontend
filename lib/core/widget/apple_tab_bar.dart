import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';

class AppleTabBar extends StatelessWidget {
  const AppleTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartCount;

  static const _items = [
    (CupertinoIcons.house, CupertinoIcons.house_fill, 'Home'),
    (CupertinoIcons.search, CupertinoIcons.search, 'Search'),
    (CupertinoIcons.bag, CupertinoIcons.bag_fill, 'Cart'),
    (CupertinoIcons.doc_text, CupertinoIcons.doc_text_fill, 'Orders'),
    (CupertinoIcons.person, CupertinoIcons.person_fill, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        // الظل برّا، لأن القص (ClipRRect) بيقص الظل لو كان جوّا
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E2E1A2E),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              // هاد اللي بيعمل الزجاج: بيغبّش المحتوى اللي ورا الشريط
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                height: 66,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xBFFFFFFF), // أبيض شفاف
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: Colors.white),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(child: _tab(i)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int index) {
    final selected = currentIndex == index;
    final (icon, activeIcon, label) = _items[index];
    final color = selected ? AppColors.primary : AppColors.darkest;

    Widget iconWidget = Icon(
      selected ? activeIcon : icon,
      size: 23,
      color: color,
    );
    if (index == 2 && cartCount > 0) {
      iconWidget = Badge(label: Text('$cartCount'), child: iconWidget);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? const Color(0x59D2A7C8) : const Color(0x00D2A7C8),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
