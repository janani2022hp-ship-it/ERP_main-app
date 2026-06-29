// services/robotics_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class RoboticsService {
  static final String _baseUrl = ApiService.studentBaseUrl;

  Future<Map<String, dynamic>?> getRobotics() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/robotics'),
            headers: ApiService.headers, // ✅ ngrok header added
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return null;
  }

  Future<bool> updateSimulation({
    required double motorSpeed,
    required double distance,
    required double battery,
    required bool sensorSimulation,
    required bool iotMonitoring,
    required bool esp32Connected,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/robotics/simulation'),
            headers: ApiService.headers, // ✅ ngrok header added
            body: jsonEncode({
              'motor_speed': motorSpeed,
              'distance': distance,
              'battery': battery,
              'sensor_simulation': sensorSimulation,
              'iot_monitoring': iotMonitoring,
              'esp32_connected': esp32Connected,
            }),
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}