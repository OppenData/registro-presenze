import '../services/auth_service.dart';

class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5001/api',
  );

  static Map<String, String> get authHeaders {
    final t = AuthService.token;
    if (t == null) throw Exception('Non autenticato');
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $t'};
  }
}
