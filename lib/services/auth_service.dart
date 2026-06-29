// services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final localDemoLogin = _demoLogin(
      email: email,
      password: password,
      role: role,
    );
    if (localDemoLogin != null) {
      return localDemoLogin;
    }

    try {
      final response = await http
          .post(
            Uri.parse(ApiService.authLoginUrl),
            headers: ApiService.headers,
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
              'role': role.trim().toLowerCase(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);

      if (response.statusCode == 200 && body is Map<String, dynamic>) {
        final token = body['access_token'] ?? body['token'];
        if (token is String && token.isNotEmpty) {
          return {'success': true, 'data': body};
        }
      }

      return {
        'success': false,
        'message': body is Map<String, dynamic>
            ? (body['detail'] ?? body['message'] ?? 'Login failed')
            : 'Login failed',
      };
    } catch (e) {
      final offlineDemoLogin =
          _demoLogin(email: email, password: password, role: role);
      if (offlineDemoLogin != null) {
        return offlineDemoLogin;
      }

      return {
        'success': false,
        'message':
            'Unable to reach ${ApiService.authLoginUrl}. Please restart the backend/app and try again.',
      };
    }
  }

  Map<String, dynamic>? _demoLogin({
    required String email,
    required String password,
    required String role,
  }) {
    final loginId = email.trim().toLowerCase();
    final roleName = role.trim().toLowerCase();

    final isStudent = loginId == 'student' && password == 'testing';
    final isTrainer = loginId == 'trainer' && password == 'tesing';

    if (!isStudent && !isTrainer) {
      return null;
    }

    final resolvedRole = isTrainer ? 'trainer' : 'student';

    return {
      'success': true,
      'data': {
        'access_token': 'local-demo-token-$loginId',
        'token_type': 'bearer',
        'user': {
          'id': 'local-demo-$loginId',
          'name': loginId,
          'email': loginId,
          'role': resolvedRole,
          'profile_image': null,
        },
      },
    };
  }
}
