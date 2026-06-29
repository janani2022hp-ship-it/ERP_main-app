// services/api_service.dart
class ApiService {
  static const _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.164.67.41:8000',
  );

  static String get baseUrl {
    final normalized = _rawBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.endsWith('/api')) {
      return normalized.substring(0, normalized.length - 4);
    }
    return normalized;
  }

  static String get studentBaseUrl => '${baseUrl}/student';
  static String get authLoginUrl => '${baseUrl}/auth/login';
  static String get healthUrl => '${baseUrl}/health';

  // Add this to every HTTP request to bypass ngrok browser warning
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  // For multipart requests (file uploads) — no Content-Type here
  static const Map<String, String> multipartHeaders = {
    'ngrok-skip-browser-warning': 'true',
  };
}
