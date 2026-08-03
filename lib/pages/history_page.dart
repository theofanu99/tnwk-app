import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';
import 'report_detail_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final reportService = ReportService();
  final authService = AuthService();
  final searchController = TextEditingController();

  late Future<List<ReportModel>> reportsFuture;

  UserModel? currentUser;
  String selectedFilter = 'all';
  String searchQuery = '';

  final filters = const [
    {'label': 'Semua', 'value': 'all'},
    {'label': 'Menunggu', 'value': 'pending'},
    {'label': 'Diproses', 'value': 'process'},
    {'label': 'Selesai', 'value': 'done'},
    {'label': 'Darurat', 'value': 'emergency'},
  ];

  @override
  void initState() {
    super.initState();
    reportsFuture = loadReportsByRole();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<List<ReportModel>> loadReportsByRole() async {
    final user = await authService.getCurrentUser();

    if (mounted) {
      setState(() {
        currentUser = user;
      });
    }

    return reportService.getReports();
  }

  Future<void> refreshReports() async {
    setState(() {
      reportsFuture = loadReportsByRole();
    });

    await reportsFuture;
  }

  String normalizeStatus(String status) {
    final value = status.toLowerCase();

    if (value == 'pending' || value == 'menunggu') return 'pending';
    if (value == 'process' || value == 'diproses') return 'process';
    if (value == 'done' || value == 'selesai') return 'done';

    return 'pending';
  }

  String normalizePriority(String priority) {
    final value = priority.toLowerCase();

    if (value == 'emergency' || value == 'darurat') return 'emergency';
    if (value == 'high') return 'high';

    return 'normal';
  }

  List<ReportModel> applyFilterAndSearch(List<ReportModel> reports) {
    List<ReportModel> filtered = reports;

    if (selectedFilter == 'emergency') {
      filtered = filtered.where((report) {
        return normalizePriority(report.priority) == 'emergency';
      }).toList();
    } else if (selectedFilter != 'all') {
      filtered = filtered.where((report) {
        return normalizeStatus(report.status) == selectedFilter;
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase();

      filtered = filtered.where((report) {
        return report.type.toLowerCase().contains(query) ||
            report.locationName.toLowerCase().contains(query) ||
            report.reporterName.toLowerCase().contains(query) ||
            report.reporterEmail.toLowerCase().contains(query) ||
            report.description.toLowerCase().contains(query) ||
            getStatusText(report.status, report.priority)
                .toLowerCase()
                .contains(query);
      }).toList();
    }

    return filtered;
  }

  Color getStatusColor(String status, String priority) {
    final normalizedStatus = normalizeStatus(status);
    final normalizedPriority = normalizePriority(priority);

    if (normalizedPriority == 'emergency') return AppColors.danger;
    if (normalizedStatus == 'done') return AppColors.success;
    if (normalizedStatus == 'process') return AppColors.warning;

    return AppColors.danger;
  }

  String getStatusText(String status, String priority) {
    final normalizedStatus = normalizeStatus(status);
    final normalizedPriority = normalizePriority(priority);

    if (normalizedPriority == 'emergency') return 'Darurat';
    if (normalizedStatus == 'done') return 'Selesai';
    if (normalizedStatus == 'process') return 'Diproses';

    return 'Menunggu';
  }

  String getSubtitle() {
    if (currentUser?.role == 'warga') {
      return 'Menampilkan laporan milik akun kamu.';
    }

    if (currentUser?.role == 'petugas') {
      return 'Menampilkan semua laporan untuk ditangani petugas.';
    }

    if (currentUser?.role == 'admin') {
      return 'Menampilkan semua laporan untuk monitoring admin.';
    }

    return 'Filter dan cari laporan berdasarkan data kejadian.';
  }

  Widget filterChip({
    required String label,
    required String value,
  }) {
    final isSelected = selectedFilter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textDark,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
        onSelected: (_) {
          setState(() {
            selectedFilter = value;
          });
        },
      ),
    );
  }

  InputDecoration searchDecoration() {
    return InputDecoration(
      hintText: 'Cari laporan, lokasi, pelapor...',
      prefixIcon: const Icon(
        Icons.search_rounded,
        color: AppColors.textMuted,
      ),
      suffixIcon: searchQuery.isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                searchController.clear();
                setState(() {
                  searchQuery = '';
                });
              },
            )
          : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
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
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget reportCard(ReportModel report) {
    final color = getStatusColor(report.status, report.priority);
    final date = DateFormat('dd MMM yyyy, HH:mm').format(report.createdAt);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReportDetailPage(report: report),
          ),
        );

        refreshReports();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.11),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                Icons.report_problem_rounded,
                color: color,
                size: 25,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    report.locationName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  if (currentUser?.role != 'warga') ...[
                    const SizedBox(height: 3),
                    Text(
                      report.reporterEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    getStatusText(report.status, report.priority),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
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
                Icons.search_off_rounded,
                size: 48,
                color: AppColors.textMuted,
              ),
              SizedBox(height: 12),
              Text(
                'Laporan tidak ditemukan',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget errorState(Object error) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            'Gagal memuat data laporan: $error',
            style: const TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Laporan',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                getSubtitle(),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                decoration: searchDecoration(),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: filters.map((filter) {
                    return filterChip(
                      label: filter['label']!,
                      value: filter['value']!,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: refreshReports,
                  child: FutureBuilder<List<ReportModel>>(
                    future: reportsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return errorState(snapshot.error!);
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final allReports = snapshot.data ?? [];
                      final reports = applyFilterAndSearch(allReports);

                      if (reports.isEmpty) {
                        return emptyState();
                      }

                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          return reportCard(reports[index]);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}