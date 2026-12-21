/// Build with: flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
/// Defaults to the hosted library API over HTTPS.
class Env {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://library.almanarsoft.com/api/v1',
  );
}
