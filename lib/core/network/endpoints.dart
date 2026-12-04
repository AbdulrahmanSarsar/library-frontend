/// Every path from the API contract (library-backend/docs/api/openapi.yaml).
/// Names follow each operationId. Change the contract first, then this file.
class Endpoints {
  Endpoints._();

  // Auth
  static const register = '/auth/register';
  static const login = '/auth/login';
  static const logout = '/auth/logout';
  static const me = '/auth/me';

  // Profile
  static const profile =
      '/profile'; // GET getProfile, POST updateProfile (multipart)
  static const changePassword = '/profile/password';
  static const updateLocale = '/profile/locale';
  static const updateFcmToken = '/profile/fcm-token';

  // Catalog
  static const categories = '/categories';
  static String categoryBooks(int categoryId) =>
      '/categories/$categoryId/books';
  static const books = '/books';
  static String book(int bookId) => '/books/$bookId';
  static const search = '/search';

  // Orders
  static const orders = '/orders'; // GET listOrders, POST createOrder
  static String order(int orderId) => '/orders/$orderId';
  static String confirmReceipt(int orderId) => '/orders/$orderId/status';

  // Borrowings
  static const borrowings = '/borrowings';

  // Favorites
  static const favorites = '/favorites';
  static String favorite(int bookId) =>
      '/favorites/$bookId'; // POST add, DELETE remove

  // Notifications
  static const notifications = '/notifications';
  static const unreadNotificationsCount = '/notifications/unread-count';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const markAllNotificationsRead = '/notifications/read-all';

  // Stats
  static const myStats = '/stats';

  // System
  static const health = '/health';
}
