import 'endpoints.dart';
import 'library_api.dart';

/// Transactional WhatsApp operations remain behind the library API. The
/// application never receives the provider's credentials or sends messages.
class WhatsAppApi {
  const WhatsAppApi(this.api);

  final LibraryApi api;

  Future<void> requestPasswordReset(String phone, String language) async {
    await api.request(
      'POST',
      Endpoints.forgotPassword,
      language,
      body: {'phone': phone},
      expectedStatus: 202,
    );
  }

  Future<void> resetPassword({
    required String phone,
    required String code,
    required String password,
    required String passwordConfirmation,
    required String language,
  }) async {
    await api.request(
      'POST',
      Endpoints.resetPassword,
      language,
      body: {
        'phone': phone,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      expectedStatus: 200,
    );
  }

  Future<void> requestOrderNotifications(String language) async {
    await api.request(
      'POST',
      Endpoints.requestWhatsAppNotifications,
      language,
      body: {},
      authenticated: true,
      expectedStatus: 202,
    );
  }

  Future<void> confirmOrderNotifications(String code, String language) async {
    final response = await api.request(
      'POST',
      Endpoints.confirmWhatsAppNotifications,
      language,
      body: {'code': code},
      authenticated: true,
      expectedStatus: 200,
    );
    _requirePreference(response, true);
  }

  Future<void> disableOrderNotifications(String language) async {
    final response = await api.request(
      'PATCH',
      Endpoints.whatsAppNotifications,
      language,
      body: {'enabled': false},
      authenticated: true,
      expectedStatus: 200,
    );
    _requirePreference(response, false);
  }

  void _requirePreference(Map<String, dynamic> response, bool enabled) {
    final data = response['data'];
    if (data is! Map || data['whatsapp_notifications_enabled'] != enabled) {
      throw const FormatException('Unconfirmed WhatsApp preference');
    }
  }
}
