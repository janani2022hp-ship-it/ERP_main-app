// services/role_dashboard_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class RoleDashboardService {
  Future<Map<String, dynamic>?> getDashboard(String path) async {
    try {
      final response = await http
          .get(
            Uri.parse("${ApiService.baseUrl}$path"),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}