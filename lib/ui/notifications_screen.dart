import 'package:flutter/material.dart';
import 'package:library_app/ui/borrow_archive_screen.dart';
import 'package:library_app/ui/order_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List notifications = [
    {
      'group': 'Today',
      'title': '3 days left to return "The Alchemist"',
      'subtitle': 'Due date is Wed, Dec 9. Prepare it ahead of time.',
      'time': '9:00 AM',
      'icon': Icons.schedule_rounded,
      'iconColor': const Color(0xFFE67E22),
      'isUnread': true,
      'routeType': 'archive',
    },
    {
      'group': 'Today',
      'title': 'Your order ORD-2026-0131 is on the way',
      'subtitle': 'The library updated your order status to "Shipped".',
      'time': '12:30 PM',
      'icon': Icons.send_rounded,
      'iconColor': const Color(0xFF1E88E5),
      'isUnread': true,
      'routeType': 'order',
    },
    {
      'group': 'Yesterday',
      'title': '2 days overdue returning "Cities of Salt"',
      'subtitle': 'Please return it soon so you can borrow new books.',
      'time': 'Yesterday 9:00 AM',
      'icon': Icons.warning_amber_rounded,
      'iconColor': const Color(0xFFD32F2F),
      'isUnread': false,
      'routeType': 'archive',
    },
    {
      'group': 'Yesterday',
      'title': 'You received your order ORD-2026-0117',
      'subtitle': 'We wish you an enjoyable read.',
      'time': 'Yesterday 6:40 PM',
      'icon': Icons.check_rounded,
      'iconColor': const Color(0xFF2E7D32),
      'isUnread': false,
      'routeType': 'order',
    },
  ];

  void _markAllAsRead() {
    setState(() {
      for (final item in notifications) {
        item['isUnread'] = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(milliseconds: 900),
        content: Text('All notifications marked as read'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryRose = Color(0xFFE62E7A);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);

    final todayItems =
        notifications.where((n) => n['group'] == 'Today').toList();
    final yesterdayItems =
        notifications.where((n) => n['group'] == 'Yesterday').toList();

    return Scaffold(
      backgroundColor: softPinkBg,
      appBar: AppBar(
        backgroundColor: softPinkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderPink),
                  boxShadow: [
                    BoxShadow(
                      color: textDark.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: textDark,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text(
              'Mark all read',
              style: TextStyle(
                color: primaryRose,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Today', textMuted),
            const SizedBox(height: 8),
            ...todayItems.map(
              (item) => _buildNotificationCard(
                item,
                primaryRose,
                borderPink,
                textDark,
                textMuted,
              ),
            ),
            const SizedBox(height: 14),
            _buildSectionTitle('Yesterday', textMuted),
            const SizedBox(height: 8),
            ...yesterdayItems.map(
              (item) => _buildNotificationCard(
                item,
                primaryRose,
                borderPink,
                textDark,
                textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textMuted) {
    return Text(
      title,
      style: TextStyle(
        color: textMuted,
        fontWeight: FontWeight.bold,
        fontSize: 13.5,
      ),
    );
  }

  Widget _buildNotificationCard(
    Map<String, dynamic> item,
    Color primaryRose,
    Color borderPink,
    Color textDark,
    Color textMuted,
  ) {
    final bool isUnread = item['isUnread'] == true;
    final Color iconColor = item['iconColor'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isUnread ? primaryRose.withValues(alpha: 0.35) : borderPink,
        ),
        boxShadow: isUnread
            ? [
                BoxShadow(
                  color: primaryRose.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item['icon'] as IconData,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String,
                      style: TextStyle(
                        color: textDark,
                        fontWeight:
                            isUnread ? FontWeight.bold : FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['subtitle'] as String,
                      style: TextStyle(
                        color: textMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['time'] as String,
                      style: TextStyle(color: textMuted, fontSize: 11),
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
                  decoration: BoxDecoration(
                    color: primaryRose,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
