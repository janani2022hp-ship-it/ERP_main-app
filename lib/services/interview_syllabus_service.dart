// services/interview_syllabus_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class InterviewSyllabusService {
  static final _baseUrl = ApiService.baseUrl;

  Future<List<Map<String, dynamic>>> getStudentSyllabus() async {
    return _getFiles('$_baseUrl/student/profile/interview-syllabus');
  }

  Future<List<Map<String, dynamic>>> getAdminSyllabus() async {
    return _getFiles('$_baseUrl/admin/interview-syllabus');
  }

  Future<bool> uploadSyllabus({
    required String title,
    required String fileName,
    required String url,
    required String description,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/admin/interview-syllabus'),
            headers: ApiService.headers, // ✅ ngrok header added
            body: jsonEncode({
              'title': title,
              'file_name': fileName,
              'url': url,
              'description': description,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return body['success'] == true;
      }
    } catch (_) {}

    return false;
  }

  Future<bool> deleteSyllabus(String id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/admin/interview-syllabus/$id'),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return body['success'] == true;
      }
    } catch (_) {}

    return false;
  }

  Future<List<Map<String, dynamic>>> _getFiles(String url) async {
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final files = body['files'] as List? ?? const [];
        return files
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
      }
    } catch (_) {}

    return _fallbackFiles;
  }
}

const List<Map<String, dynamic>> _fallbackFiles = [
  {
    'id': 'aptitude-basics',
    'title': 'Aptitude Round Syllabus',
    'file_name': 'aptitude-round-syllabus.pdf',
    'url': 'https://example.com/syllabus/aptitude-round-syllabus.pdf',
    'uploaded_by': 'Admin',
    'uploaded_on': '12 Jun 2026',
    'description':
        'Quantitative aptitude, logical reasoning, verbal ability, and practice topics.',
  },
  {
    'id': 'technical-interview',
    'title': 'Technical Interview Syllabus',
    'file_name': 'technical-interview-syllabus.pdf',
    'url': 'https://example.com/syllabus/technical-interview-syllabus.pdf',
    'uploaded_by': 'Admin',
    'uploaded_on': '12 Jun 2026',
    'description':
        'Programming basics, SQL, APIs, projects, Git, and framework fundamentals.',
  },
];