/// Build-time settings. Override with --dart-define, e.g.
/// flutter run --dart-define=API_URL=http://127.0.0.1:8000
class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://jsonplaceholder.typicode.com');
  static const appName = 'AI-Native Starter';
}
