import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';

class ReportDetailPage extends StatefulWidget {
  final ReportModel report;

  const ReportDetailPage({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  final reportService = ReportService();
  final authService = AuthService();

  bool isLoading = false;
  UserModel? currentUser;

  @override
  void initState() {
    super.initState();
    loadCurrentUser();
  }

  Future<void> loadCurrentUser() async {
    final user = await authService.getCurrentUser();

    if (!mounted) return;

    setState(() {
      currentUser = user;
    });
  }

  bool get canUpdateStatus {
    return currentUser?.role == 'petugas' || currentUser?.role == 'admin';
  }

  bool get canDeleteReport {
    return currentUser?.role == 'admin';
  }

  Future<void> updateStatus(String status) async {
    if (!canUpdateStatus) {
      showMessage(
        'Hanya petugas/admin yang bisa update status',
        isError: true,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await reportService.updateReportStatus(
        reportId: widget.report.id,
        status: status,
      );

      if (!mounted) return;

      showMessage('Status laporan berhasil diperbarui');
      Navigator.pop(context);
    } catch (e) {
      showMessage('Gagal update status: $e', isError: true);
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> confirmDelete() async {
    if (!canDeleteReport) {
      showMessage(
        'Hanya admin yang bisa menghapus laporan',
        isError: true,
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Laporan?'),
          content: const Text(
            'Data laporan ini akan dihapus dari database MongoDB. Tindakan ini tidak bisa dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      deleteReport();
    }
  }

  Future<void> deleteReport() async {
    setState(() => isLoading = true);

    try {
      await reportService.deleteReport(widget.report.id);

      if (!mounted) return;

      showMessage('Laporan berhasil dihapus');
      Navigator.pop(context);
    } catch (e) {
      showMessage('Gagal hapus laporan: $e', isError: true);
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.replaceAll('Exception: ', '')),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  Color getStatusColor(String status, String priority) {
    final normalizedStatus = status.toLowerCase();
    final normalizedPriority = priority.toLowerCase();

    if (normalizedPriority == 'emergency' || normalizedPriority == 'darurat') {
      return AppColors.danger;
    }

    if (normalizedStatus == 'done' || normalizedStatus == 'selesai') {
      return AppColors.success;
    }

    if (normalizedStatus == 'process' || normalizedStatus == 'diproses') {
      return AppColors.warning;
    }

    return AppColors.danger;
  }

  String getStatusText(String status, String priority) {
    final normalizedStatus = status.toLowerCase();
    final normalizedPriority = priority.toLowerCase();

    if (normalizedPriority == 'emergency' || normalizedPriority == 'darurat') {
      return 'Darurat';
    }

    if (normalizedStatus == 'done' || normalizedStatus == 'selesai') {
      return 'Selesai';
    }

    if (normalizedStatus == 'process' || normalizedStatus == 'diproses') {
      return 'Diproses';
    }

    return 'Menunggu';
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget statusButton({
    required String label,
    required String status,
    required Color color,
  }) {
    final isActive = widget.report.status == status;

    return Expanded(
      child: ElevatedButton(
        onPressed: isLoading || !canUpdateStatus
            ? null
            : () => updateStatus(status),
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive ? color : color.withOpacity(0.12),
          foregroundColor: isActive ? Colors.white : color,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget roleNotice() {
    if (currentUser == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'Memuat data role pengguna...',
          style: TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      );
    }

    if (canUpdateStatus) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          currentUser?.role == 'admin'
              ? 'Mode admin: bisa update status dan hapus laporan.'
              : 'Mode petugas: bisa update status laporan.',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'Mode warga: hanya bisa melihat detail laporan.',
        style: TextStyle(
          color: AppColors.warning,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final date = DateFormat('dd MMMM yyyy, HH:mm').format(report.createdAt);
    final statusColor = getStatusColor(report.status, report.priority);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Laporan',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: AppColors.background,
        actions: [
          if (canDeleteReport)
            IconButton(
              onPressed: isLoading ? null : confirmDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            roleNotice(),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.report_problem_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    report.type,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      getStatusText(report.status, report.priority),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            infoCard(
              icon: Icons.person_outline,
              title: 'Pelapor',
              value: report.reporterName,
            ),
            infoCard(
              icon: Icons.location_on_outlined,
              title: 'Lokasi Kejadian',
              value: report.locationName,
            ),
            infoCard(
              icon: Icons.gps_fixed_rounded,
              title: 'Koordinat GPS',
              value: '${report.latitude}, ${report.longitude}',
            ),
            infoCard(
              icon: Icons.notes_rounded,
              title: 'Deskripsi',
              value: report.description,
            ),
            infoCard(
              icon: Icons.access_time_rounded,
              title: 'Waktu Laporan',
              value: date,
            ),

            const SizedBox(height: 10),

            const Text(
              'Update Status',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                statusButton(
                  label: 'Menunggu',
                  status: 'pending',
                  color: AppColors.danger,
                ),
                const SizedBox(width: 10),
                statusButton(
                  label: 'Diproses',
                  status: 'process',
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                statusButton(
                  label: 'Selesai',
                  status: 'done',
                  color: AppColors.success,
                ),
              ],
            ),

            if (canDeleteReport) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : confirmDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text(
                    'Hapus Laporan',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],

            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 18),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}