import 'package:flutter/material.dart';
import 'package:library_app/ui/home_screen.dart';
import 'package:library_app/ui/search_screen.dart';
import 'package:library_app/ui/cart_screen.dart';
import 'package:library_app/ui/orders_screen.dart';

// import 'package:maktaba/ui/orders_screen.dart';
// import 'package:maktaba/ui/account_screen.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;
  const MainLayout({super.key, this.initialIndex = 0});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final int _cartCount = 3;
  late int _currentNavIndex;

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
      backgroundColor: const Color(0xFFF2E4F3),
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          _buildTabNavigator(
            0,
            const HomeScreen(),
          ), // 04 الرئيسية (ويتفرع منها 05)
          _buildTabNavigator(1, const SearchScreen()), // 06 البحث
          _buildTabNavigator(2, const CartScreen()), // 08 السلة
          _buildTabNavigator(3, const OrdersScreen()),

          _buildTabNavigator(
            4,
            const Center(
              child: Text(
                'واجهة حسابي ستُربط هنا',
                style: TextStyle(
                  color: Color(0xFF563054),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E1A2E).withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(index: 0, icon: Icons.home_rounded, label: 'Home'),
              _buildNavItem(
                index: 1,
                icon: Icons.search_rounded,
                label: 'Search',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.shopping_bag_rounded,
                label: 'Cart',
                badgeCount: _cartCount,
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.description_rounded,
                label: 'Orders',
              ),
              _buildNavItem(
                index: 4,
                icon: Icons.person_rounded,
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabNavigator(int index, Widget screen) {
    return Navigator(
      key: _navKeys[index],
      onGenerateRoute: (settings) => MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final bool isSelected = _currentNavIndex == index;

    Widget iconWidget = Icon(
      icon,
      size: 24,
      color: isSelected ? const Color(0xFF7D4A78) : const Color(0xFF2E1A2E),
    );

    if (badgeCount > 0) {
      iconWidget = Badge(
        label: Text(
          '$badgeCount',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFD32F2F),
        child: iconWidget,
      );
    }

    return GestureDetector(
      onTap: () {
        if (_currentNavIndex == index) {
          _navKeys[index].currentState?.popUntil((route) => route.isFirst);
        } else {
          setState(() {
            _currentNavIndex = index;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF2E4F3) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget,
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF7D4A78)
                    : const Color(0x802E1A2E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
