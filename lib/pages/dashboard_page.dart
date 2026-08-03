import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/device_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';
import '../services/report_service.dart';
import '../widgets/app_header.dart';
import '../widgets/emergency_action_card.dart';
import '../widgets/incident_tile.dart';
import '../widgets/map_preview_card.dart';
import '../widgets/metric_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/section_header.dart';

class DashboardPage extends StatefulWidget {
  final Function(String pageKey)? onNavigate;

  const DashboardPage({
    super.key,
    this.onNavigate,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final reportService = ReportService();
  final deviceService = DeviceService();
  final authService = AuthService();

  late Future<Map<String, dynamic>> dashboardFuture;

  @override
  void initState() {
    super.initState();
    dashboardFuture = loadDashboardData();
  }

  Future<Map<String, dynamic>> loadDashboardData() async {
    final user = await authService.getCurrentUser();

    final results = await Future.wait([
      reportService.getReports(),
      deviceService.getDevices(),
    ]);

    return {
      'user': user,
      'reports': results[0] as List<ReportModel>,
      'devices': results[1] as List<DeviceModel>,
    };
  }

  Future<void> refreshDashboard() async {
    setState(() {
      dashboardFuture = loadDashboardData();
    });

    await dashboardFuture;
  }

  int countByStatus(List<ReportModel> reports, String status) {
    return reports.where((report) => report.status == status).length;
  }

  int countEmergency(List<ReportModel> reports) {
    return reports.where((report) {
      return report.priority == 'emergency' ||
          report.status == 'panic_triggered';
    }).length;
  }

  int countActiveReports(List<ReportModel> reports) {
    return reports.where((report) {
      return report.status != 'done' && report.status != 'selesai';
    }).length;
  }

  int countOnlineDevices(List<DeviceModel> devices) {
    return devices.where((device) {
      return device.status == 'online' ||
          device.status == 'active' ||
          device.status == 'aktif';
    }).length;
  }

  Color getStatusColor(String status, String priority) {
    final statusValue = status.toLowerCase();
    final priorityValue = priority.toLowerCase();

    if (statusValue == 'done' || statusValue == 'selesai') {
      return AppColors.success;
    }

    if (statusValue == 'process' || statusValue == 'diproses') {
      return AppColors.warning;
    }

    if (statusValue == 'panic_triggered' || priorityValue == 'emergency') {
      return AppColors.danger;
    }

    return AppColors.danger;
  }

  String getStatusText(String status, String priority) {
    final statusValue = status.toLowerCase();
    final priorityValue = priority.toLowerCase();

    if (statusValue == 'done' || statusValue == 'selesai') {
      return 'Selesai';
    }

    if (statusValue == 'process' || statusValue == 'diproses') {
      return 'Diproses';
    }

    if (statusValue == 'panic_triggered' || priorityValue == 'emergency') {
      return 'Darurat';
    }

    return 'Menunggu';
  }

  String getHeroSubtitle(String role) {
    if (role == 'warga') {
      return 'Laporkan konflik gajah dan pantau status laporan kamu.';
    }

    if (role == 'petugas') {
      return 'Pantau laporan warga, status IoT, dan lokasi kejadian.';
    }

    if (role == 'admin') {
      return 'Kelola seluruh laporan, perangkat IoT, dan monitoring sistem.';
    }

    return 'Pantau laporan konflik gajah dan sistem peringatan dini.';
  }

  String formatReportTime(DateTime date) {
    return DateFormat('dd MMM, HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refreshDashboard,
          child: FutureBuilder<Map<String, dynamic>>(
            future: dashboardFuture,
            builder: (context, snapshot) {
              final user = snapshot.data?['user'] as UserModel?;
              final reports =
                  snapshot.data?['reports'] as List<ReportModel>? ?? [];
              final devices =
                  snapshot.data?['devices'] as List<DeviceModel>? ?? [];

              final role = user?.role ?? 'warga';

              final emergencyCount = countEmergency(reports);
              final processCount = countByStatus(reports, 'process');
              final doneCount = countByStatus(reports, 'done');
              final activeCount = countActiveReports(reports);
              final onlineDeviceCount = countOnlineDevices(devices);
              final latestReports = reports.take(3).toList();

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppHeader(),
                    const SizedBox(height: 22),

                    HeroDashboardCard(
                      role: role,
                      userName: user?.name ?? 'User',
                      subtitle: getHeroSubtitle(role),
                      onlineDeviceCount: onlineDeviceCount,
                    ),

                    const SizedBox(height: 22),

                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    if (snapshot.hasError)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.danger.withOpacity(0.20),
                          ),
                        ),
                        child: Text(
                          'Gagal memuat dashboard: ${snapshot.error}',
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                    if (role == 'warga')
                      WargaDashboardMetrics(
                        totalReports: reports.length,
                        activeReports: activeCount,
                        doneReports: doneCount,
                      )
                    else
                      PetugasAdminDashboardMetrics(
                        emergencyCount: emergencyCount,
                        processCount: processCount,
                        doneCount: doneCount,
                      ),

                    const SizedBox(height: 24),

                    if (role == 'warga') ...[
                      const SectionHeader(
                        title: 'Aksi Warga',
                        actionText: 'Cepat',
                      ),
                      const SizedBox(height: 12),
                      const EmergencyActionCard(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: QuickActionCard(
                              title: 'Buat Laporan',
                              subtitle: 'Laporkan kejadian baru',
                              icon: Icons.assignment_add,
                              color: AppColors.primary,
                              onTap: () {
                                widget.onNavigate?.call('report');
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: QuickActionCard(
                              title: 'Riwayat Saya',
                              subtitle: 'Cek status laporan',
                              icon: Icons.history_rounded,
                              color: AppColors.blue,
                              onTap: () {
                                widget.onNavigate?.call('history');
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else if (role == 'petugas') ...[
                      const SectionHeader(
                        title: 'Aksi Petugas',
                        actionText: 'Monitoring',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: QuickActionCard(
                              title: 'Status IoT',
                              subtitle: '$onlineDeviceCount device online',
                              icon: Icons.sensors_rounded,
                              color: AppColors.blue,
                              onTap: () {
                                widget.onNavigate?.call('device');
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: QuickActionCard(
                              title: 'Peta Laporan',
                              subtitle: 'Lihat titik kejadian',
                              icon: Icons.map_rounded,
                              color: AppColors.primary,
                              onTap: () {
                                widget.onNavigate?.call('map');
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const SectionHeader(
                        title: 'Aksi Admin',
                        actionText: 'Full Access',
                      ),
                      const SizedBox(height: 12),
                      const EmergencyActionCard(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: QuickActionCard(
                              title: 'Semua Laporan',
                              subtitle: 'Kelola data laporan',
                              icon: Icons.assignment_rounded,
                              color: AppColors.primary,
                              onTap: () {
                                widget.onNavigate?.call('history');
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: QuickActionCard(
                              title: 'IoT Device',
                              subtitle: '$onlineDeviceCount device online',
                              icon: Icons.sensors_rounded,
                              color: AppColors.blue,
                              onTap: () {
                                widget.onNavigate?.call('device');
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),

                    if (role != 'warga') ...[
                      const SectionHeader(
                        title: 'Peta Laporan',
                        actionText: 'Data GPS',
                      ),
                      const SizedBox(height: 12),
                      const MapPreviewCard(),
                      const SizedBox(height: 24),
                    ],

                    SectionHeader(
                      title: role == 'warga'
                          ? 'Laporan Saya'
                          : 'Laporan Terbaru',
                      actionText: 'Riwayat',
                    ),
                    const SizedBox(height: 12),

                    if (latestReports.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 42,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum ada laporan',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: latestReports.map((report) {
                          return IncidentTile(
                            title: report.type,
                            location: report.locationName,
                            status: getStatusText(
                              report.status,
                              report.priority,
                            ),
                            time: formatReportTime(report.createdAt),
                            color: getStatusColor(
                              report.status,
                              report.priority,
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class WargaDashboardMetrics extends StatelessWidget {
  final int totalReports;
  final int activeReports;
  final int doneReports;

  const WargaDashboardMetrics({
    super.key,
    required this.totalReports,
    required this.activeReports,
    required this.doneReports,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: MetricCard(
            title: 'Laporan',
            value: totalReports.toString().padLeft(2, '0'),
            icon: Icons.assignment_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            title: 'Aktif',
            value: activeReports.toString().padLeft(2, '0'),
            icon: Icons.pending_actions_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            title: 'Selesai',
            value: doneReports.toString().padLeft(2, '0'),
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class PetugasAdminDashboardMetrics extends StatelessWidget {
  final int emergencyCount;
  final int processCount;
  final int doneCount;

  const PetugasAdminDashboardMetrics({
    super.key,
    required this.emergencyCount,
    required this.processCount,
    required this.doneCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: MetricCard(
            title: 'Darurat',
            value: emergencyCount.toString().padLeft(2, '0'),
            icon: Icons.warning_rounded,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            title: 'Diproses',
            value: processCount.toString().padLeft(2, '0'),
            icon: Icons.sync_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            title: 'Selesai',
            value: doneCount.toString().padLeft(2, '0'),
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class HeroDashboardCard extends StatelessWidget {
  final String role;
  final String userName;
  final String subtitle;
  final int onlineDeviceCount;

  const HeroDashboardCard({
    super.key,
    required this.role,
    required this.userName,
    required this.subtitle,
    required this.onlineDeviceCount,
  });

  String getRoleText() {
    if (role == 'admin') return 'Admin';
    if (role == 'petugas') return 'Petugas';
    return 'Warga';
  }

  IconData getRoleIcon() {
    if (role == 'admin') return Icons.admin_panel_settings_rounded;
    if (role == 'petugas') return Icons.verified_user_rounded;
    return Icons.person_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF062E24),
            Color(0xFF116149),
            Color(0xFF1D8A64),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -22,
            child: Icon(
              Icons.park_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      getRoleIcon(),
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${getRoleText()} Mode',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Halo,\n$userName',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFFE8F5EF),
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),

              // FIX OVERFLOW HP: sebelumnya Row, sekarang Wrap
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _heroInfo(
                    Icons.location_on_rounded,
                    'TNWK',
                  ),
                  if (role == 'warga')
                    _heroInfo(
                      Icons.mobile_friendly_rounded,
                      'Mobile Report',
                    )
                  else
                    _heroInfo(
                      Icons.sensors_rounded,
                      '$onlineDeviceCount Device Aktif',
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroInfo(IconData icon, String text) {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 160,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}