import '../../../core/network/endpoints.dart';
import '../../../core/network/library_api.dart';

class LibraryNotification {
  const LibraryNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
    this.bookId,
    this.readAt,
  });

  final String id;
  final String? type;
  final String title;
  final String body;
  final DateTime? createdAt;
  final int? orderId;
  final int? bookId;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  factory LibraryNotification.fromJson(Map<String, dynamic> json) =>
      LibraryNotification(
        id: json['id'] as String,
        type: json['type'] as String?,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
        orderId: json['order_id'] as int?,
        bookId: json['book_id'] as int?,
        readAt: DateTime.tryParse(json['read_at']?.toString() ?? ''),
      );

  LibraryNotification markedRead() => LibraryNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    createdAt: createdAt,
    orderId: orderId,
    bookId: bookId,
    readAt: readAt ?? DateTime.now(),
  );
}

typedef NotificationPage = ({
  List<LibraryNotification> notifications,
  int lastPage,
});

class NotificationsApi {
  const NotificationsApi(this.api);
  final LibraryApi api;

  Future<NotificationPage> list(String language, int page) async {
    final payload = await api.request(
      'GET',
      Endpoints.notifications,
      language,
      authenticated: true,
      query: {'page': '$page'},
    );
    return (
      notifications: (payload['data'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(LibraryNotification.fromJson)
          .toList(),
      lastPage: (payload['meta'] as Map<String, dynamic>)['last_page'] as int,
    );
  }

  Future<int> unreadCount(String language) async {
    final response = await api.request(
      'GET',
      Endpoints.unreadNotificationsCount,
      language,
      authenticated: true,
    );
    return (response['data'] as Map<String, dynamic>)['count'] as int;
  }

  Future<void> markRead(String id, String language) async {
    await api.request(
      'PATCH',
      Endpoints.markNotificationRead(id),
      language,
      authenticated: true,
    );
  }

  Future<void> markAllRead(String language) async {
    await api.request(
      'PATCH',
      Endpoints.markAllNotificationsRead,
      language,
      authenticated: true,
    );
  }

  // Firebase device registration uses a real token only, once the native app
  // is configured. Never synthesize a token or fail login if push is unavailable.
  Future<void> updateFcmToken(String? token, String language) async {
    await api.request(
      'POST',
      Endpoints.fcmToken,
      language,
      body: {'fcm_token': token},
      authenticated: true,
    );
  }
}
