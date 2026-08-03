import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

import 'dashboard_page.dart';
import 'report_page.dart';
import 'history_page.dart';
import 'device_page.dart';
import 'map_page.dart';
import 'profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final authService = AuthService();

  UserModel? currentUser;
  bool isLoading = true;
  int selectedIndex = 0;

  List<Widget> pages = [];
  List<BottomNavigationBarItem> navItems = [];

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user = await authService.getCurrentUser();

    setState(() {
      currentUser = user;
      selectedIndex = 0;
      buildMenuByRole();
      isLoading = false;
    });
  }

  void navigateFromDashboard(String pageKey) {
    final role = currentUser?.role ?? 'warga';

    int targetIndex = 0;

    if (role == 'admin') {
      if (pageKey == 'report') targetIndex = 1;
      if (pageKey == 'device') targetIndex = 2;
      if (pageKey == 'map') targetIndex = 3;
      if (pageKey == 'history') targetIndex = 4;
      if (pageKey == 'profile') targetIndex = 5;
    } else if (role == 'petugas') {
      if (pageKey == 'device') targetIndex = 1;
      if (pageKey == 'map') targetIndex = 2;
      if (pageKey == 'history') targetIndex = 3;
      if (pageKey == 'profile') targetIndex = 4;
    } else {
      if (pageKey == 'report') targetIndex = 1;
      if (pageKey == 'history') targetIndex = 2;
      if (pageKey == 'profile') targetIndex = 3;
    }

    setState(() {
      selectedIndex = targetIndex;
    });
  }

  void buildMenuByRole() {
    final role = currentUser?.role ?? 'warga';

    if (role == 'admin') {
      pages = [
        DashboardPage(onNavigate: navigateFromDashboard),
        const ReportPage(),
        const DevicePage(),
        const MapPage(),
        const HistoryPage(),
        const ProfilePage(),
      ];

      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_add),
          label: 'Lapor',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.sensors_rounded),
          label: 'IoT',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.map_rounded),
          label: 'Peta',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history_rounded),
          label: 'Riwayat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ];
    } else if (role == 'petugas') {
      pages = [
        DashboardPage(onNavigate: navigateFromDashboard),
        const DevicePage(),
        const MapPage(),
        const HistoryPage(),
        const ProfilePage(),
      ];

      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.sensors_rounded),
          label: 'IoT',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.map_rounded),
          label: 'Peta',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history_rounded),
          label: 'Riwayat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ];
    } else {
      pages = [
        DashboardPage(onNavigate: navigateFromDashboard),
        const ReportPage(),
        const HistoryPage(),
        const ProfilePage(),
      ];

      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_add),
          label: 'Lapor',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history_rounded),
          label: 'Riwayat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          items: navItems,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          elevation: 0,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}