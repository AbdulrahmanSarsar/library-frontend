import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/orders/ui/order_details.dart';
import 'package:library_app/features/profile/ui/borrow_archive_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List notifications = [
    {
      'groupKey': 'today',
      'title': '3 days left to return "The Alchemist"',
      'subtitle': 'Due date is Wed, Dec 9. Prepare it ahead of time.',
      'time': '9:00 AM',
      'icon': Icons.schedule_rounded,
      'iconColor': AppColors.preparing,
      'isUnread': true,
      'routeType': 'archive',
    },
    {
      'groupKey': 'today',
      'title': 'Your order ORD-2026-0131 is on the way',
      'subtitle': 'The library updated your order status to "Shipped".',
      'time': '12:30 PM',
      'icon': Icons.send_rounded,
      'iconColor': AppColors.sent,
      'isUnread': true,
      'routeType': 'order',
    },
    {
      'groupKey': 'yesterday',
      'title': '2 days overdue returning "Cities of Salt"',
      'subtitle': 'Please return it soon so you can borrow new books.',
      'time': 'Yesterday 9:00 AM',
      'icon': Icons.warning_amber_rounded,
      'iconColor': AppColors.error,
      'isUnread': false,
      'routeType': 'archive',
    },
    {
      'groupKey': 'yesterday',
      'title': 'You received your order ORD-2026-0117',
      'subtitle': 'We wish you an enjoyable read.',
      'time': 'Yesterday 6:40 PM',
      'icon': Icons.check_rounded,
      'iconColor': AppColors.delivered,
      'isUnread': false,
      'routeType': 'order',
    },
  ];

  void _markAllAsRead(AppLocalizations t) {
    setState(() {
      for (final item in notifications) {
        item['isUnread'] = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 900),
        backgroundColor: AppColors.dark,
        content: Text(t.allNotificationsRead),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final todayItems = notifications
        .where((n) => n['groupKey'] == 'today')
        .toList();
    final yesterdayItems = notifications
        .where((n) => n['groupKey'] == 'yesterday')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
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
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          t.notifications,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _markAllAsRead(t),
            child: Text(
              t.markAllRead,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(t.today),
            const SizedBox(height: 8),
            ...todayItems.map((item) => _buildNotificationCard(item)),
            const SizedBox(height: 16),
            _buildSectionTitle(t.yesterday),
            const SizedBox(height: 8),
            ...yesterdayItems.map((item) => _buildNotificationCard(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.dark,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final bool isUnread = item['isUnread'] == true;
    final Color iconColor = item['iconColor'] as Color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PremiumCard(
        padding: const EdgeInsets.all(14),
        radius: 22,
        color: isUnread ? Colors.white : Colors.white.withValues(alpha: 0.72),
        side: BorderSide(
          color: isUnread
              ? AppColors.primary.withValues(alpha: 0.4)
              : Colors.transparent,
          width: 1.5,
        ),
        onTap: () {
          setState(() {
            item['isUnread'] = false;
          });
          final routeType = item['routeType'] as String?;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => routeType == 'order'
                  ? const OrderDetailsScreen()
                  : const BorrowArchiveScreen(),
            ),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(item['icon'] as IconData, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'] as String,
                    style: TextStyle(
                      color: AppColors.darkest,
                      fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['subtitle'] as String,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['time'] as String,
                    style: const TextStyle(color: Colors.black45, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (isUnread) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
