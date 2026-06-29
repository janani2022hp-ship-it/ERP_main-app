import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../services/api_service.dart';

class ParentNotificationService {
  static final _baseUrl = ApiService.baseUrl;

  Future<List<ParentNotification>> fetchNotifications() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/parent/notifications'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final items = body['notifications'];
        if (items is List) {
          return items
              .whereType<Map<String, dynamic>>()
              .map(ParentNotification.fromJson)
              .toList();
        }
      }
    } catch (_) {}

    return const [];
  }
}

class ParentNotification {
  final String title;
  final String message;
  final String priority;

  const ParentNotification({
    required this.title,
    required this.message,
    required this.priority,
  });

  factory ParentNotification.fromJson(Map<String, dynamic> json) {
    return ParentNotification(
      title: json['title']?.toString() ?? 'Placement Update',
      message: json['message']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Medium',
    );
  }
}
