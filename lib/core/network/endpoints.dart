/// Every API path, as listed in library-backend/docs/api/API.md
/// (also at https://library.almanarsoft.com/docs/).
class Endpoints {
  Endpoints._();

  // Auth
  static const register = '/auth/register';
  static const login = '/auth/login';
  static const logout = '/auth/logout';
  static const deleteAccount = '/auth/account';
  static const me = '/auth/me';
  static const forgotPassword = '/auth/password/forgot';
  static const resetPassword = '/auth/password/reset';

  // Profile
  static const profile =
      '/profile'; // GET getProfile, POST updateProfile (multipart)
  static const changePassword = '/profile/password';
  static const updateLocale = '/profile/locale';
  static const fcmToken = '/profile/fcm-token';
  static const requestWhatsAppNotifications =
      '/profile/whatsapp-notifications/request';
  static const confirmWhatsAppNotifications =
      '/profile/whatsapp-notifications/confirm';
  static const whatsAppNotifications = '/profile/whatsapp-notifications';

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
  static String cancelOrder(int orderId) => '/orders/$orderId/cancel';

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

  // System
  static const health = '/health';
}
