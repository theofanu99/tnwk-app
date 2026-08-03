import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/app_colors.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final reportService = ReportService();
  late Future<List<ReportModel>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = reportService.getReports();
  }

  Future<void> refreshReports() async {
    setState(() {
      reportsFuture = reportService.getReports();
    });

    await reportsFuture;
  }

  Color getMarkerColor(ReportModel report) {
    final priority = report.priority.toLowerCase();
    final status = report.status.toLowerCase();

    if (priority == 'emergency' || priority == 'darurat') {
      return AppColors.danger;
    }

    if (status == 'done' || status == 'selesai') {
      return AppColors.success;
    }

    if (status == 'process' || status == 'diproses') {
      return AppColors.warning;
    }

    return AppColors.danger;
  }

  String getStatusText(ReportModel report) {
    final priority = report.priority.toLowerCase();
    final status = report.status.toLowerCase();

    if (priority == 'emergency' || priority == 'darurat') {
      return 'Darurat';
    }

    if (status == 'done' || status == 'selesai') {
      return 'Selesai';
    }

    if (status == 'process' || status == 'diproses') {
      return 'Diproses';
    }

    return 'Menunggu';
  }

  List<ReportModel> getValidLocationReports(List<ReportModel> reports) {
    return reports.where((report) {
      return report.latitude != 0 && report.longitude != 0;
    }).toList();
  }

  void showReportDetail(ReportModel report) {
    final color = getMarkerColor(report);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: color,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      report.type,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _infoRow(
                icon: Icons.person_outline,
                title: 'Pelapor',
                value: report.reporterName,
              ),
              _infoRow(
                icon: Icons.place_outlined,
                title: 'Lokasi',
                value: report.locationName,
              ),
              _infoRow(
                icon: Icons.gps_fixed_rounded,
                title: 'Koordinat',
                value: '${report.latitude}, ${report.longitude}',
              ),
              _infoRow(
                icon: Icons.info_outline_rounded,
                title: 'Status',
                value: getStatusText(report),
              ),
              _infoRow(
                icon: Icons.notes_rounded,
                title: 'Deskripsi',
                value: report.description,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Marker buildMarker(ReportModel report) {
    final color = getMarkerColor(report);

    return Marker(
      point: LatLng(report.latitude, report.longitude),
      width: 48,
      height: 48,
      child: GestureDetector(
        onTap: () => showReportDetail(report),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.18),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const defaultCenter = LatLng(-5.112, 105.752);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<ReportModel>>(
          future: reportsFuture,
          builder: (context, snapshot) {
            final reports = snapshot.data ?? [];
            final validReports = getValidLocationReports(reports);

            final center = validReports.isNotEmpty
                ? LatLng(
                    validReports.first.latitude,
                    validReports.first.longitude,
                  )
                : defaultCenter;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peta Laporan',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Titik lokasi laporan konflik gajah.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: refreshReports,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),

                if (snapshot.connectionState == ConnectionState.waiting)
                  const LinearProgressIndicator(),

                if (snapshot.hasError)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Gagal memuat peta: ${snapshot.error}',
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Row(
                    children: [
                      _legend(
                        color: AppColors.danger,
                        label: 'Darurat/Menunggu',
                      ),
                      const SizedBox(width: 10),
                      _legend(
                        color: AppColors.warning,
                        label: 'Diproses',
                      ),
                      const SizedBox(width: 10),
                      _legend(
                        color: AppColors.success,
                        label: 'Selesai',
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: center,
                        initialZoom: 13,
                        minZoom: 5,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.ews_tnwk_app',
                        ),
                        MarkerLayer(
                          markers: validReports.map(buildMarker).toList(),
                        ),
                      ],
                    ),
                  ),
                ),

                if (validReports.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Text(
                      'Belum ada laporan dengan koordinat GPS valid.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _legend({
    required Color color,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: color, size: 10),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}