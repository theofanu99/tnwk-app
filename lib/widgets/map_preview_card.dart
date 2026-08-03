import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/app_colors.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class MapPreviewCard extends StatelessWidget {
  const MapPreviewCard({super.key});

  List<ReportModel> getValidReports(List<ReportModel> reports) {
    return reports.where((report) {
      return report.latitude != 0 && report.longitude != 0;
    }).toList();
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

  Marker buildMarker(ReportModel report) {
    final color = getMarkerColor(report);

    return Marker(
      point: LatLng(report.latitude, report.longitude),
      width: 38,
      height: 38,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Colors.white,
              size: 13,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportService = ReportService();

    return FutureBuilder<List<ReportModel>>(
      future: reportService.getReports(),
      builder: (context, snapshot) {
        final reports = snapshot.data ?? [];
        final validReports = getValidReports(reports);

        final center = validReports.isNotEmpty
            ? LatLng(validReports.first.latitude, validReports.first.longitude)
            : const LatLng(-5.3971, 105.2668); // Bandar Lampung default

        return Container(
          width: double.infinity,
          height: 240,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 12,
                  minZoom: 5,
                  maxZoom: 18,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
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

              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${validReports.length} titik laporan',
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (snapshot.connectionState == ConnectionState.waiting)
                const Positioned.fill(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (validReports.isEmpty &&
                  snapshot.connectionState != ConnectionState.waiting)
                Positioned.fill(
                  child: Container(
                    color: Colors.white.withOpacity(0.86),
                    child: const Center(
                      child: Text(
                        'Belum ada laporan dengan GPS valid',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}