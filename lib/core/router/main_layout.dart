import 'dart:async';

import 'package:flutter/material.dart';
import 'package:library_app/core/notifications/device_push.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/features/home/ui/notifications_screen.dart';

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

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  late int _currentNavIndex;
  final _homeRefresh = ValueNotifier<int>(0);
  final _push = DevicePush.shared;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  String? _language;
  bool _openingInbox = false;

  @override
  void initState() {
    super.initState();
    _currentNavIndex = widget.initialIndex;
    WidgetsBinding.instance.addObserver(this);
    final push = _push;
    if (push == null) return;
    _subscriptions.add(
      push.tokenRefresh.listen((_) => _syncPush(), onError: (_) {}),
    );
    _subscriptions.add(
      push.foregroundMessages.listen((_) => _onPush(), onError: (_) {}),
    );
    _subscriptions.add(
      push.openedMessages.listen((_) => _openPushInbox(), onError: (_) {}),
    );
    unawaited(_checkInitialMessage());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = apiLanguage(context);
    if (_language == language) return;
    _language = language;
    final push = _push;
    if (push != null) unawaited(push.registration.start(language));
  }

  void _syncPush() {
    final language = _language;
    final push = _push;
    if (mounted && language != null && push != null) {
      unawaited(push.registration.sync(language));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncPush();
  }

  Future<void> _checkInitialMessage() async {
    try {
      if (await _push?.initialMessage() != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openPushInbox());
      }
    } on Exception {
      // An unavailable Firebase service must not prevent login.
    }
  }

  void _onPush() {
    if (!mounted || !LibraryApi.shared.signedIn) return;
    _homeRefresh.value++;
    _push?.refreshInbox();
    if (_openingInbox) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          words(context, 'عندك إشعار جديد', 'You have a new notification'),
        ),
        action: SnackBarAction(
          label: words(context, 'عرض', 'View'),
          onPressed: _openPushInbox,
        ),
      ),
    );
  }

  Future<void> _openPushInbox() async {
    if (!mounted || !LibraryApi.shared.signedIn || _openingInbox) return;
    _openingInbox = true;
    try {
      // Never trust push data as an order ID or display private payloads:
      // fetch the currently authenticated reader's actual notifications.
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
      );
    } finally {
      _openingInbox = false;
      if (mounted) _homeRefresh.value++;
    }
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
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    final push = _push;
    if (push != null) unawaited(push.registration.stop());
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
