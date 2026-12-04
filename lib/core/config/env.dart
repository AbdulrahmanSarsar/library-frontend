/// Build with: flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
/// Defaults to the Android emulator's view of `php artisan serve`.
class Env {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}
