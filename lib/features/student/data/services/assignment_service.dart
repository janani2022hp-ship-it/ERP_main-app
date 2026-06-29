import 'package:http/http.dart' as http;

import '../../../../services/api_service.dart';

class AssignmentService {

  Future<bool> submitAssignment(int assignmentId) async {

    try {

      final response = await http.post(
        Uri.parse(
          "${ApiService.studentBaseUrl}/submit-assignment/$assignmentId",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {
        return true;
      }

      return false;

    } catch (e) {

      print(e);
      return false;
    }
  }
}
