import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/report_model.dart';
import 'api_config.dart';
import 'auth_service.dart';

class ReportService {
  final AuthService authService = AuthService();

  Future<Map<String, String>> getHeaders() async {
    final token = await authService.getToken();

    print('AUTH TOKEN REPORT SERVICE: $token');

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<List<ReportModel>> getReports({String? userId}) async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/reports'),
      headers: headers,
    );

    print('GET REPORTS STATUS: ${response.statusCode}');
    print('GET REPORTS BODY: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data laporan: ${response.body}');
    }

    final List data = jsonDecode(response.body);

    return data.map((item) {
      return ReportModel.fromJson(item);
    }).toList();
  }

  Future<void> createReport(ReportModel report) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/reports'),
      headers: headers,
      body: jsonEncode(report.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal mengirim laporan: ${response.body}');
    }
  }

  Future<void> updateReportStatus({
    required String reportId,
    required String status,
  }) async {
    final headers = await getHeaders();

    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/reports/$reportId/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal update status laporan: ${response.body}');
    }
  }

  Future<void> deleteReport(String reportId) async {
    final headers = await getHeaders();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/reports/$reportId'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal hapus laporan: ${response.body}');
    }
  }
}