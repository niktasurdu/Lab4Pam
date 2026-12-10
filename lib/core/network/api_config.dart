/// Configurația serviciului Web (varianta 2).
class ApiConfig {
  ApiConfig._();

  static const baseUrl = 'https://test-api-jlbn.onrender.com/lab2026/v2';

  static const feed = '/feed';
  static const feedDetails = '/feed/details';

  /// Serverul de pe Render "adoarme" când nu e folosit; primul request
  /// poate dura ~30-50 s, de aceea timeout-ul e generos.
  static const timeout = Duration(seconds: 60);
}
