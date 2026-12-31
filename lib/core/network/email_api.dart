import 'endpoints.dart';
import 'library_api.dart';

class EmailApi {
  const EmailApi(this.api);
  final LibraryApi api;

  Future<void> requestPasswordReset(String email, String language) async {
    await api.request(
      'POST',
      Endpoints.forgotPassword,
      language,
      body: {'email': email},
      expectedStatus: 202,
    );
  }

  Future<void> resetPassword({
    required String email,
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
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      expectedStatus: 200,
    );
  }

  Future<void> requestVerification({
    required String email,
    required String password,
    required String language,
  }) async {
    await api.request(
      'POST',
      Endpoints.requestEmailVerification,
      language,
      body: {'email': email, 'password': password},
      authenticated: true,
      expectedStatus: 202,
    );
  }

  Future<void> confirmVerification({
    required String email,
    required String code,
    required String language,
  }) async {
    final response = await api.request(
      'POST',
      Endpoints.confirmEmailVerification,
      language,
      body: {'email': email, 'code': code},
      authenticated: true,
      expectedStatus: 200,
    );
    final data = response['data'];
    if (data is! Map ||
        data['email_verified'] != true ||
        data['email']?.toString().toLowerCase() != email.toLowerCase()) {
      throw const FormatException('Unconfirmed email verification');
    }
  }
}
