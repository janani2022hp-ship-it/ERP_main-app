import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../services/api_service.dart';

class ParentAttendanceService {
  static final String baseUrl = ApiService.baseUrl;

  final http.Client _client;

  ParentAttendanceService({http.Client? client})
    : _client = client ?? http.Client();

  /// Fetch full attendance details for a student including login/logout status.
  Future<ParentAttendanceDetails?> fetchAttendanceDetails(
    String studentId,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/parent/students/$studentId/attendance-details'),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return ParentAttendanceDetails.fromJson(data);
        }
      }
    } catch (_) {
      // ignore errors and return null for caller handling
    }
    return null;
  }

  /// Fetch just the history records for the student.
  Future<List<ParentAttendanceRecord>> fetchAttendanceHistory(
    String studentId,
  ) async {
    final details = await fetchAttendanceDetails(studentId);
    return details?.records ?? [];
  }

  /// Fetch latest login/logout status for the student.
  Future<ParentLoginStatus> fetchLoginLogoutStatus(String studentId) async {
    final details = await fetchAttendanceDetails(studentId);
    return ParentLoginStatus(
      currentStatus: details?.currentLoginStatus ?? 'Unknown',
      lastLoginTime: details?.lastLoginTime ?? 'N/A',
      lastLogoutTime: details?.lastLogoutTime ?? 'N/A',
      attendanceRate: details?.attendanceRate ?? '0%',
    );
  }
}

class ParentAttendanceDetails {
  final String studentId;
  final String studentName;
  final String currentLoginStatus;
  final String lastLoginTime;
  final String lastLogoutTime;
  final String attendanceRate;
  final List<ParentAttendanceRecord> records;

  const ParentAttendanceDetails({
    required this.studentId,
    required this.studentName,
    required this.currentLoginStatus,
    required this.lastLoginTime,
    required this.lastLogoutTime,
    required this.attendanceRate,
    required this.records,
  });

  factory ParentAttendanceDetails.fromJson(Map<String, dynamic> json) {
    return ParentAttendanceDetails(
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? 'Student',
      currentLoginStatus: json['currentLoginStatus']?.toString() ?? 'Unknown',
      lastLoginTime: json['lastLoginTime']?.toString() ?? 'N/A',
      lastLogoutTime: json['lastLogoutTime']?.toString() ?? 'N/A',
      attendanceRate: json['attendanceRate']?.toString() ?? '0%',
      records:
          (json['records'] as List<dynamic>?)
              ?.map(
                (item) => ParentAttendanceRecord.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'currentLoginStatus': currentLoginStatus,
      'lastLoginTime': lastLoginTime,
      'lastLogoutTime': lastLogoutTime,
      'attendanceRate': attendanceRate,
      'records': records.map((record) => record.toJson()).toList(),
    };
  }
}

class ParentAttendanceRecord {
  final String date;
  final String loginTime;
  final String logoutTime;
  final String classStatus;
  final String remarks;

  const ParentAttendanceRecord({
    required this.date,
    required this.loginTime,
    required this.logoutTime,
    required this.classStatus,
    required this.remarks,
  });

  factory ParentAttendanceRecord.fromJson(Map<String, dynamic> json) {
    return ParentAttendanceRecord(
      date: json['date']?.toString() ?? '',
      loginTime: json['loginTime']?.toString() ?? 'N/A',
      logoutTime: json['logoutTime']?.toString() ?? 'N/A',
      classStatus: json['classStatus']?.toString() ?? 'Absent',
      remarks: json['remarks']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'loginTime': loginTime,
      'logoutTime': logoutTime,
      'classStatus': classStatus,
      'remarks': remarks,
    };
  }
}

class ParentLoginStatus {
  final String currentStatus;
  final String lastLoginTime;
  final String lastLogoutTime;
  final String attendanceRate;

  const ParentLoginStatus({
    required this.currentStatus,
    required this.lastLoginTime,
    required this.lastLogoutTime,
    required this.attendanceRate,
  });
}
