import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../services/api_service.dart';

class ParentPlacementMonitorService {
  static final String baseUrl = ApiService.baseUrl;

  Future<Map<String, dynamic>?> fetchPlacementMonitor() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/parent/placement-monitor'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return null;
  }
}
