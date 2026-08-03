import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/device_model.dart';
import 'api_config.dart';

class DeviceService {
  Future<List<DeviceModel>> getDevices() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/devices'),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data device: ${response.body}');
    }

    final List data = jsonDecode(response.body);

    return data.map((item) {
      return DeviceModel.fromJson(item);
    }).toList();
  }
}