import 'package:flutter/material.dart';
import 'package:library_app/core/notifications/android_push.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/orders/ui/order_details.dart';

import '../../orders/data/orders_api.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../data/notifications_api.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.api});
  final NotificationsApi? api;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationsApi get _api =>
      widget.api ?? NotificationsApi(LibraryApi.shared);
  String? _language;
  List<LibraryNotification> _notifications = [];
  int _page = 1;
  int _lastPage = 1;
  int _generation = 0;
  bool _loading = true;
  bool _failed = false;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    AndroidPush.shared?.refreshSignal.addListener(_onPush);
  }

  void _onPush() {
    if (mounted && _language != null && !_updating) _load(1);
  }

  @override
  void dispose() {
    AndroidPush.shared?.refreshSignal.removeListener(_onPush);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = apiLanguage(context);
    if (language != _language) {
      _language = language;
      _load(1);
    }
  }

  Future<void> _load(int page) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final result = await _api.list(_language!, page);
      if (!mounted || generation != _generation) return;
      setState(() {
        _notifications = result.notifications;
        _page = page;
        _lastPage = result.lastPage;
        _loading = false;
      });
    } on Exception {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _error(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is ApiFailure && error.message.isNotEmpty
              ? error.message
              : words(
                  context,
                  'تعذّر تحديث الإشعارات',
                  'Could not update notifications',
                ),
        ),
      ),
    );
  }

  Future<void> _markAllAsRead(AppLocalizations t) async {
    if (_updating || _loading || _failed) return;
    setState(() => _updating = true);
    final language = _language!;
    try {
      await _api.markAllRead(language);
      if (!mounted) return;
      setState(
        () =>
            _notifications = _notifications.map((n) => n.markedRead()).toList(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 900),
          backgroundColor: AppColors.dark,
          content: Text(t.allNotificationsRead),
        ),
      );
      await _load(_page);
    } on Exception catch (error) {
      _error(error);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _open(LibraryNotification item) async {
    if (_updating) return;
    setState(() => _updating = true);
    try {
      if (item.isUnread) {
        await _api.markRead(item.id, _language!);
        if (!mounted) return;
        setState(() {
          _notifications = _notifications
              .map((n) => n.id == item.id ? n.markedRead() : n)
              .toList();
        });
      }
      if (!mounted) return;
      if (item.orderId != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailsScreen(
              orderId: item.orderId,
              api: OrdersApi(_api.api),
            ),
          ),
        );
      } else if (item.bookId != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BookDetails(bookId: item.bookId),
          ),
        );
      }
      if (mounted) await _load(_page);
    } on Exception catch (error) {
      _error(error);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  String _group(LibraryNotification item, AppLocalizations t) {
    final local = item.createdAt?.toLocal();
    if (local == null) {
      return words(context, 'إشعارات سابقة', 'Earlier notifications');
    }
    final today = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(today, local)) return t.today;
    if (DateUtils.isSameDay(today.subtract(const Duration(days: 1)), local)) {
      return t.yesterday;
    }
    return MaterialLocalizations.of(context).formatMediumDate(local);
  }

  String _time(LibraryNotification item) {
    final date = item.createdAt?.toLocal();
    return date == null
        ? '—'
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(date));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final groups = <String, List<LibraryNotification>>{};
    for (final notification in _notifications) {
      groups.putIfAbsent(_group(notification, t), () => []).add(notification);
    }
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
            onPressed:
                _loading || _updating || _failed || _notifications.isEmpty
                ? null
                : () => _markAllAsRead(t),
            child: Text(
              t.markAllRead,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _loading
          ? const NotificationsSkeleton()
          : _failed
          ? AppStateView.error(context, onRetry: () => _load(_page))
          : RefreshIndicator(
              onRefresh: () => _load(1),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (_notifications.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 70),
                      child: AppStateView.empty(
                        context,
                        icon: Icons.notifications_none_rounded,
                        title: words(
                          context,
                          'لا توجد إشعارات',
                          'No notifications',
                        ),
                        subtitle: words(
                          context,
                          'ستظهر تحديثات طلباتك ومواعيد الإرجاع هنا.',
                          'Order updates and return reminders will appear here.',
                        ),
                      ),
                    ),
                  for (final group in groups.entries) ...[
                    _buildSectionTitle(group.key),
                    const SizedBox(height: 8),
                    ...group.value.map(_buildNotificationCard),
                    const SizedBox(height: 16),
                  ],
                  if (_page > 1 || _page < _lastPage)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _page > 1 && !_updating
                              ? () => _load(_page - 1)
                              : null,
                          child: Text(words(context, 'السابق', 'Previous')),
                        ),
                        TextButton(
                          onPressed: _page < _lastPage && !_updating
                              ? () => _load(_page + 1)
                              : null,
                          child: Text(words(context, 'التالي', 'Next')),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      color: AppColors.dark,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    ),
  );

  Widget _buildNotificationCard(LibraryNotification item) {
    final isUnread = item.isUnread;
    final (icon, iconColor) = switch (item.type) {
      'return_reminder' => (Icons.schedule_rounded, AppColors.preparing),
      'order_cancelled' => (Icons.cancel_rounded, AppColors.error),
      'order_placed' => (Icons.check_rounded, AppColors.delivered),
      'status_changed' => (Icons.send_rounded, AppColors.sent),
      _ => (Icons.notifications_rounded, AppColors.primary),
    };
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
        onTap: _updating ? null : () => _open(item),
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
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      color: AppColors.darkest,
                      fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _time(item),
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
