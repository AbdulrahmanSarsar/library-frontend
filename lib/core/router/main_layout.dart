import 'package:flutter/material.dart';

import '../../features/basket/data/library_cart.dart';

import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/apple_tab_bar.dart';
import 'package:library_app/features/basket/ui/basket_screen.dart';
import 'package:library_app/features/home/ui/home_screen.dart';
import 'package:library_app/features/orders/ui/orders_screen.dart';
import 'package:library_app/features/search/ui/search_screen.dart';
import 'package:library_app/features/profile/ui/profile_screen.dart';

// import 'package:maktaba/ui/orders_screen.dart';
// import 'package:maktaba/ui/account_screen.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;
  const MainLayout({super.key, this.initialIndex = 0});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  late int _currentNavIndex;
  final _homeRefresh = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _currentNavIndex = widget.initialIndex;
  }

  // مفاتيح مستقلة لكل تبويب للحفاظ على الشريط السفلي عند الدخول لصفحات فرعية مثل (05)
  final List<GlobalKey<NavigatorState>> _navKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // لجعل خلفية الشريط العائم شفافة فوق المحتوى
      backgroundColor: AppColors.lightest,
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          _buildTabNavigator(
            0,
            HomeScreen(refreshSignal: _homeRefresh),
          ), // 04 الرئيسية (ويتفرع منها 05)
          _buildTabNavigator(1, const SearchScreen()), // 06 البحث
          _buildTabNavigator(2, const CartScreen()), // 08 السلة
          _buildTabNavigator(3, const OrdersScreen()),

          _buildTabNavigator(4, const ProfileScreen()),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: LibraryCart.shared,
        builder: (_, _) => AppleTabBar(
          currentIndex: _currentNavIndex,
          cartCount: LibraryCart.shared.lines.fold(
            0,
            (total, line) => total + line.quantity,
          ),
          onTap: _onTabTap,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _homeRefresh.dispose();
    super.dispose();
  }

  void _onTabTap(int index) {
    if (index == 0) _homeRefresh.value++;
    if (_currentNavIndex == index) {
      _navKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _currentNavIndex = index);
    }
  }

  Widget _buildTabNavigator(int index, Widget screen) {
    return Navigator(
      key: _navKeys[index],
      onGenerateRoute: (settings) => MaterialPageRoute(builder: (_) => screen),
    );
  }
}
