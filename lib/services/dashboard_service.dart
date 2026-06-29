// services/dashboard_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class DashboardService {
  Future<Map<String, dynamic>?> getDashboard() async {
    try {
      final response = await http
          .get(
            Uri.parse("${ApiService.studentBaseUrl}/dashboard"),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      print("✅ Status: ${response.statusCode}");
      print("✅ Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("❌ Bad status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return null;
    }
  }
}