import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final items = [
      (CupertinoIcons.house, CupertinoIcons.house_fill, t.navHome),
      (CupertinoIcons.search, CupertinoIcons.search, t.navSearch),
      (CupertinoIcons.bag, CupertinoIcons.bag_fill, t.navCart),
      (CupertinoIcons.doc_text, CupertinoIcons.doc_text_fill, t.navOrders),
      (CupertinoIcons.person, CupertinoIcons.person_fill, t.navProfile),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            boxShadow: const [
              BoxShadow(
                color: AppColors.tabBarShadow,
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                height: 60,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.glass,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: Colors.white),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(child: _tab(i, items[i])),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, (IconData, IconData, String) item) {
    final selected = currentIndex == index;
    final (icon, activeIcon, label) = item;
    final color = selected ? AppColors.primary : AppColors.darkest;

    Widget iconWidget = Icon(
      selected ? activeIcon : icon,
      size: 26,
      color: color,
    );
    if (index == 2 && cartCount > 0) {
      iconWidget = Badge(label: Text('$cartCount'), child: iconWidget);
    }

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.tabHighlight
                : AppColors.tabHighlightOff,
            borderRadius: BorderRadius.circular(30),
          ),
          child: iconWidget,
        ),
      ),
    );
  }
}
