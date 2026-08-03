import 'dart:convert';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class PanicService {
  final AuthService authService = AuthService();

  Future<Map<String, String>> getHeaders() async {
    final token = await authService.getToken();

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> triggerPanicButton({
    required double latitude,
    required double longitude,
    String locationName = 'Lokasi GPS pengguna',
    String speakerDeviceId = 'SPEAKER_001',
    int duration = 30,
  }) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/panic/app-trigger'),
      headers: headers,
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
        'locationName': locationName,
        'speakerDeviceId': speakerDeviceId,
        'duration': duration,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal trigger panic button: ${response.body}');
    }
  }
}