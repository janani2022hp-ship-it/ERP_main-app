// services/placement_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class PlacementService {
  static final String _baseUrl = ApiService.studentBaseUrl;

  Future<Map<String, dynamic>?> getPlacement() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/placement'),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return null;
  }

  Future<bool> apply(String companyId) => _postApplication(companyId, 'apply');

  Future<bool> cancel(String companyId) =>
      _postApplication(companyId, 'cancel');

  Future<bool> uploadResume(
    String companyId,
    String fileName, {
    String uploadType = 'pdf',
    String source = 'computer',
    String? link,
    String? localPath,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/placement/$companyId/resume'),
            headers: ApiService.headers, // ✅ ngrok header added
            body: jsonEncode({
              'file_name': fileName,
              'upload_type': uploadType,
              'source': source,
              if (link != null && link.trim().isNotEmpty) 'link': link.trim(),
              if (localPath != null && localPath.trim().isNotEmpty)
                'local_path': localPath.trim(),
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

  Future<bool> deleteResume(String companyId) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/placement/$companyId/resume'),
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

  Future<String?> downloadCompanyResume(
    String companyId,
    String fileName,
  ) async {
    return _downloadPdf(
      Uri.parse(
        '$_baseUrl/placement/$companyId/resume/${Uri.encodeComponent(fileName)}',
      ),
      fileName,
    );
  }

  Future<String?> downloadResumeTemplate(
    String templateId,
    String fileName,
  ) async {
    return _downloadPdf(
      Uri.parse('$_baseUrl/placement/resume/templates/$templateId/download'),
      fileName,
    );
  }

  Future<String?> buildResumeWithAi(Map<String, String> details) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/placement/resume/ai-build'),
            headers: ApiService.headers, // ✅ ngrok header added
            body: jsonEncode(details),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return body['resume']?.toString();
      }
    } catch (_) {}

    return null;
  }

  Future<String?> downloadAiResume(Map<String, String> details) async {
    final name = details['name']?.trim();
    return _downloadPdf(
      Uri.parse('$_baseUrl/placement/resume/ai-build/download'),
      _aiResumeFileName(name == null || name.isEmpty ? 'student' : name),
      method: 'POST',
      body: details,
    );
  }

  Future<List<String>> generateInterviewQuestions({
    required String round,
    required String topic,
    required String difficulty,
    int count = 6,
  }) async {
    final body = await _postAiPractice(
      '$_baseUrl/placement/interview/questions',
      {
        'round': round,
        'topic': topic,
        'difficulty': difficulty,
        'count': count,
      },
    );
    return _stringList(body?['questions']);
  }

  Future<List<Map<String, dynamic>>> generateQuiz({
    required String round,
    required String topic,
    required String difficulty,
    int count = 5,
  }) async {
    final body = await _postAiPractice(
      '$_baseUrl/placement/interview/quiz',
      {
        'round': round,
        'topic': topic,
        'difficulty': difficulty,
        'count': count,
      },
    );
    final quiz = body?['quiz'];
    if (quiz is! List) return const [];
    return quiz.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>?> submitMockTest({
    required String round,
    required String topic,
    required String difficulty,
    required List<Map<String, dynamic>> quiz,
    required Map<int, String> answers,
  }) async {
    final payloadAnswers = answers.map(
      (index, answer) => MapEntry(index.toString(), answer),
    );
    return _postAiPractice(
      '$_baseUrl/placement/interview/mock-test/submit',
      {
        'round': round,
        'topic': topic,
        'difficulty': difficulty,
        'quiz': quiz,
        'answers': payloadAnswers,
      },
    );
  }

  Future<Map<String, dynamic>?> _postAiPractice(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiService.headers, // ✅ ngrok header added
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return null;
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }

  Future<String?> _downloadPdf(
    Uri uri,
    String fileName, {
    String method = 'GET',
    Map<String, String>? body,
  }) async {
    try {
      final response = method == 'POST'
          ? await http
                .post(
                  uri,
                  headers: ApiService.headers, // ✅ ngrok header added
                  body: jsonEncode(body ?? {}),
                )
                .timeout(const Duration(seconds: 10))
          : await http
                .get(
                  uri,
                  headers: ApiService.headers, // ✅ ngrok header added
                )
                .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final downloads = _downloadsDirectory();
      if (!downloads.existsSync()) {
        downloads.createSync(recursive: true);
      }

      final safeName = _safeFileName(fileName);
      final file = File('${downloads.path}${Platform.pathSeparator}$safeName');
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file.path;
    } catch (_) {}

    return null;
  }

  Directory _downloadsDirectory() {
    final userProfile = Platform.environment['USERPROFILE'];
    if (Platform.isWindows && userProfile != null && userProfile.isNotEmpty) {
      return Directory('$userProfile${Platform.pathSeparator}Downloads');
    }

    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      return Directory('$home${Platform.pathSeparator}Downloads');
    }

    return Directory.current;
  }

  String _safeFileName(String value) {
    final cleaned = value
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '-')
        .replaceAll(RegExp(r'\s+'), '-')
        .toLowerCase();
    return cleaned.endsWith('.pdf') ? cleaned : '$cleaned.pdf';
  }

  String _aiResumeFileName(String name) {
    final safe = name
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '-')
        .replaceAll(RegExp(r'\s+'), '-')
        .toLowerCase();
    return '${safe.isEmpty ? 'student' : safe}-ai-resume.pdf';
  }

  Future<bool> _postApplication(String companyId, String action) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/placement/$companyId/$action'),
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
}