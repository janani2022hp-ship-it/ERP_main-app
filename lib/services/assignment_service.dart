// services/assignment_service.dart

import 'package:http/http.dart' as http;
import 'api_service.dart';

class AssignmentService {
  Future<bool> submitAssignment(
    String assignmentId,
    String studentId,
    String filePath,
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("${ApiService.studentBaseUrl}/submit-assignment"),
    );

    // ✅ ngrok header added for multipart request
    request.headers.addAll(ApiService.multipartHeaders);

    request.fields['assignment_id'] = assignmentId;
    request.fields['student_id'] = studentId;
    request.files.add(
      await http.MultipartFile.fromPath('file', filePath),
    );

    final response = await request.send();
    return response.statusCode == 200;
  }
}