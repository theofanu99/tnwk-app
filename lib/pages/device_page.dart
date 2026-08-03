import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/device_model.dart';
import '../services/device_service.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

class _DevicePageState extends State<DevicePage> {
  final deviceService = DeviceService();

  late Future<List<DeviceModel>> deviceFuture;

  @override
  void initState() {
    super.initState();
    deviceFuture = deviceService.getDevices();
  }

  Future<void> refreshDevices() async {
    setState(() {
      deviceFuture = deviceService.getDevices();
    });

    await deviceFuture;
  }

  Color getStatusColor(String status) {
    final value = status.toLowerCase();

    if (value == 'online' || value == 'active' || value == 'aktif') {
      return AppColors.success;
    }

    if (value == 'offline' || value == 'inactive' || value == 'off') {
      return AppColors.danger;
    }

    return AppColors.warning;
  }

  String getStatusText(String status) {
    final value = status.toLowerCase();

    if (value == 'online' || value == 'active' || value == 'aktif') {
      return 'Aktif';
    }

    if (value == 'offline' || value == 'inactive' || value == 'off') {
      return 'Offline';
    }

    return status;
  }

  IconData getDeviceIcon(String type) {
    final value = type.toLowerCase();

    if (value.contains('camera') || value.contains('kamera')) {
      return Icons.photo_camera_rounded;
    }

    if (value.contains('speaker')) {
      return Icons.volume_up_rounded;
    }

    if (value.contains('panic')) {
      return Icons.emergency_share_rounded;
    }

    if (value.contains('sensor')) {
      return Icons.sensors_rounded;
    }

    return Icons.devices_other_rounded;
  }

  String getDeviceTypeLabel(String type) {
    final value = type.toLowerCase();

    if (value.contains('camera') || value.contains('kamera')) {
      return 'Camera';
    }

    if (value.contains('speaker')) {
      return 'Speaker';
    }

    if (value.contains('panic')) {
      return 'Panic Button';
    }

    if (value.contains('sensor')) {
      return 'Sensor';
    }

    return type;
  }

  int countActiveDevices(List<DeviceModel> devices) {
    return devices.where((device) {
      final status = device.status.toLowerCase();
      return status == 'online' || status == 'active' || status == 'aktif';
    }).length;
  }

  int countOfflineDevices(List<DeviceModel> devices) {
    return devices.where((device) {
      final status = device.status.toLowerCase();
      return status == 'offline' || status == 'inactive' || status == 'off';
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<DeviceModel>>(
          future: deviceFuture,
          builder: (context, snapshot) {
            final devices = snapshot.data ?? [];
            final activeCount = countActiveDevices(devices);
            final offlineCount = countOfflineDevices(devices);

            return RefreshIndicator(
              onRefresh: refreshDevices,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Status IoT Device',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Pantau perangkat IoT yang terhubung dengan sistem EWS TNWK.',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 22),

                          Row(
                            children: [
                              Expanded(
                                child: DeviceSummaryCard(
                                  title: 'Total',
                                  value: devices.length.toString(),
                                  icon: Icons.devices_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DeviceSummaryCard(
                                  title: 'Aktif',
                                  value: activeCount.toString(),
                                  icon: Icons.check_circle_rounded,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DeviceSummaryCard(
                                  title: 'Offline',
                                  value: offlineCount.toString(),
                                  icon: Icons.cancel_rounded,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            'Daftar Perangkat',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),

                          if (snapshot.connectionState ==
                              ConnectionState.waiting)
                            const Padding(
                              padding: EdgeInsets.only(top: 80),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),

                          if (snapshot.hasError)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.danger.withOpacity(0.20),
                                ),
                              ),
                              child: Text(
                                'Gagal memuat device: ${snapshot.error}',
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                          if (!snapshot.hasError &&
                              snapshot.connectionState !=
                                  ConnectionState.waiting &&
                              devices.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(26),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.devices_other_outlined,
                                    color: AppColors.textMuted,
                                    size: 46,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Belum ada device',
                                    style: TextStyle(
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Device IoT akan muncul setelah terdaftar di sistem.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  if (!snapshot.hasError &&
                      snapshot.connectionState != ConnectionState.waiting &&
                      devices.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final device = devices[index];

                            return DeviceCard(
                            name: device.name,
                            guid: device.guid,
                            type: getDeviceTypeLabel(device.type),
                            status: getStatusText(device.status),
                            statusColor: getStatusColor(device.status),
                            icon: getDeviceIcon(device.type),
                            lat: device.lat,
                            lng: device.lng,
                            locationName: 'Lokasi device',
                          );
                          },
                          childCount: devices.length,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class DeviceSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const DeviceSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class DeviceCard extends StatelessWidget {
  final String name;
  final String guid;
  final String type;
  final String status;
  final Color statusColor;
  final IconData icon;
  final double lat;
  final double lng;
  final String locationName;

  const DeviceCard({
    super.key,
    required this.name,
    required this.guid,
    required this.type,
    required this.status,
    required this.statusColor,
    required this.icon,
    required this.lat,
    required this.lng,
    required this.locationName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Text(
                  type,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                _InfoLine(
                  icon: Icons.qr_code_rounded,
                  text: guid,
                ),
                const SizedBox(height: 6),
                _InfoLine(
                  icon: Icons.location_on_outlined,
                  text: locationName.isEmpty ? 'Lokasi belum tersedia' : locationName,
                ),
                const SizedBox(height: 6),
                _InfoLine(
                  icon: Icons.explore_outlined,
                  text: '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}