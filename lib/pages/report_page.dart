import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/app_colors.dart';
import '../models/report_model.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/report_service.dart';
import '../widgets/basic_page.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  final reportService = ReportService();
  final locationService = LocationService();
  final authService = AuthService();

  String selectedType = 'Gajah masuk kebun';
  bool isLoading = false;

  final reportTypes = [
    'Gajah masuk kebun',
    'Gajah dekat permukiman',
    'Kerusakan tanaman',
    'Suara gajah terdeteksi',
    'Lainnya',
  ];

  @override
  void dispose() {
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> submitReport() async {
    if (locationController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      showMessage('Lokasi dan deskripsi wajib diisi', isError: true);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final user = await authService.getCurrentUser();

      if (user == null) {
        showMessage('User belum login', isError: true);
        setState(() => isLoading = false);
        return;
      }

      final position = await locationService.getCurrentLocation();
      final id = const Uuid().v4();

      final report = ReportModel(
        id: id,
        userId: user.id,
        reporterName: user.name,
        reporterEmail: user.email,
        type: selectedType,
        description: descriptionController.text.trim(),
        locationName: locationController.text.trim(),
        latitude: position.latitude,
        longitude: position.longitude,
        status: 'pending',
        priority: selectedType == 'Gajah dekat permukiman' ? 'high' : 'normal',
        createdAt: DateTime.now(),
      );

      await reportService.createReport(report);

      locationController.clear();
      descriptionController.clear();

      showMessage('Laporan berhasil dikirim');
    } catch (e) {
      showMessage('Gagal kirim laporan: $e', isError: true);
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.replaceAll('Exception: ', '')),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: AppColors.primary),
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BasicPage(
      title: 'Buat Laporan',
      subtitle: 'Kirim laporan konflik gajah sesuai akun login.',
      child: Column(
        children: [
          TextField(
            controller: locationController,
            decoration: inputDecoration(
              label: 'Lokasi Kejadian',
              icon: Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: selectedType,
            decoration: inputDecoration(
              label: 'Jenis Kejadian',
              icon: Icons.warning_amber_outlined,
            ),
            items: reportTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedType = value!;
              });
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: descriptionController,
            maxLines: 5,
            decoration: inputDecoration(
              label: 'Deskripsi Kejadian',
              icon: Icons.notes_rounded,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : submitReport,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                isLoading ? 'Mengirim...' : 'Kirim Laporan',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.textMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}