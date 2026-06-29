// services/course_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class CourseService {
  Future<List<Map<String, dynamic>>> getCourses() async {
    try {
      final response = await http
          .get(
            Uri.parse("${ApiService.studentBaseUrl}/courses"),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final courses = body["courses"] as List<dynamic>? ?? [];
        return courses.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}