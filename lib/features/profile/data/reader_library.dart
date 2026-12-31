import '../../orders/data/orders_api.dart';
import '../../../core/network/transaction_type.dart';

DateTime? _date(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '')?.toLocal();

DateTime? orderReceivedDate(OrderJson order) {
  if ((order['status'] as Map?)?['value'] != 'received') return null;
  final entries = (order['timeline'] as List<dynamic>? ?? []).whereType<Map>();
  return _date(
    entries.where((row) => row['status'] == 'received').lastOrNull?['at'],
  );
}

DateTime calendarDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

class ReaderBorrow {
  const ReaderBorrow({
    required this.orderId,
    required this.bookId,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.category,
    required this.quantity,
    required this.dueDate,
    required this.receivedAt,
    required this.returnedAt,
  });

  final int orderId;
  final int? bookId;
  final String title;
  final String? author;
  final String? coverUrl;
  final String? category;
  final int quantity;
  final DateTime? dueDate;
  final DateTime? receivedAt;
  final DateTime? returnedAt;

  bool get returned => returnedAt != null;

  int? daysLeft(DateTime now) => dueDate == null
      ? null
      : calendarDay(dueDate!).difference(calendarDay(now)).inDays;

  bool overdue(DateTime now) => !returned && (daysLeft(now) ?? 0) < 0;

  double progress(DateTime now) {
    if (dueDate == null || receivedAt == null) return 0;
    final length = calendarDay(dueDate!)
        .difference(calendarDay(receivedAt!))
        .inDays;
    if (length <= 0) return 1;
    return ((length - (daysLeft(now) ?? length)) / length)
        .clamp(0.0, 1.0)
        .toDouble();
  }
}

class ReaderLibrary {
  ReaderLibrary(this.orders);

  final List<OrderJson> orders;

  static Future<ReaderLibrary> load(OrdersApi api, String language) async =>
      ReaderLibrary(await api.listAll(language));

  List<ReaderBorrow> get borrows => [
    for (final order in orders)
      if ((order['status'] as Map?)?['value'] == 'received')
        for (final item
            in (order['items'] as List<dynamic>? ?? []).whereType<Map>())
          if (!isSaleItem(item))
            ReaderBorrow(
              orderId: order['id'] as int,
              bookId: (item['book'] as Map?)?['id'] as int?,
              title: (item['book'] as Map?)?['title'] as String? ?? '',
              author:
                  ((item['book'] as Map?)?['author'] as Map?)?['name']
                      as String?,
              coverUrl: (item['book'] as Map?)?['cover_url'] as String?,
              category:
                  ((item['book'] as Map?)?['category'] as Map?)?['name']
                      as String?,
              quantity: item['quantity'] as int? ?? 0,
              dueDate: DateTime.tryParse(item['return_date']?.toString() ?? ''),
              receivedAt: orderReceivedDate(order),
              returnedAt: _date(item['returned_at']),
            ),
  ];

  int get activeCopies => borrows
      .where((item) => !item.returned)
      .fold(0, (total, item) => total + item.quantity);

  // Count received copies by actual receipt date; count order states separately
  // by creation date. Preparing, sent and cancelled orders are not loans.
  ReaderStatistics statistics(DateTime now, int months) {
    final start = DateTime(now.year, now.month - months + 1);
    final end = DateTime(now.year, now.month + 1);
    bool within(DateTime? date) =>
        date != null &&
        !date.isBefore(start) &&
        date.isBefore(end) &&
        !date.isAfter(now);
    final received = borrows.where((item) => within(item.receivedAt)).toList();
    final categoryCounts = <String, int>{};
    final monthCounts = List<int>.filled(months, 0);
    for (final item in received) {
      final d = item.receivedAt!;
      final index = (d.year - start.year) * 12 + d.month - start.month;
      monthCounts[index] += item.quantity;
      if (item.category?.trim().isNotEmpty == true) {
        categoryCounts.update(
          item.category!,
          (c) => c + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    final statuses = <String, int>{};
    for (final order in orders) {
      if (!within(_date(order['created_at']))) continue;
      final status = (order['status'] as Map?)?['value'] as String?;
      if (status != null) {
        statuses.update(status, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final categories = categoryCounts.entries.toList()
      ..sort(
        (a, b) => b.value != a.value
            ? b.value.compareTo(a.value)
            : a.key.compareTo(b.key),
      );
    return ReaderStatistics(
      start: start,
      months: monthCounts,
      totalCopies: received.fold(0, (sum, item) => sum + item.quantity),
      statuses: statuses,
      favoriteCategory: categories.firstOrNull,
    );
  }
}

class ReaderStatistics {
  const ReaderStatistics({
    required this.start,
    required this.months,
    required this.totalCopies,
    required this.statuses,
    required this.favoriteCategory,
  });
  final DateTime start;
  final List<int> months;
  final int totalCopies;
  final Map<String, int> statuses;
  final MapEntry<String, int>? favoriteCategory;

  int get orderCount => statuses.values.fold(0, (sum, count) => sum + count);
}
