import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../home/patient_home_screen.dart';
import 'doctors_screen.dart';
import '../appointments/appointments_screen.dart';
import '../maps/map_screen.dart';
import 'patient_profile_screen.dart';

class PatientShell extends StatefulWidget {
  const PatientShell({super.key});

  @override
  State<PatientShell> createState() => PatientShellState();
}

class PatientShellState extends State<PatientShell> {
  int _currentTab = 0;

  void setTab(int index) {
    setState(() {
      _currentTab = index;
    });
  }

  final List<Widget> _pages = [
    const PatientHomeScreen(),
    const DoctorsScreen(),
    const AppointmentsScreen(),
    const MapScreen(),
    const PatientProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: _buildBottomNav(),
      body: IndexedStack(
        index: _currentTab,
        children: _pages,
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 16.0,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, LucideIcons.home, "Home"),
              _buildNavItem(1, LucideIcons.search, "Doctors"),
              _buildNavItem(2, LucideIcons.calendarDays, "Appointments"),
              _buildNavItem(3, LucideIcons.map, "Map"),
              _buildNavItem(4, LucideIcons.user, "Profile"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTab = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? AppColors.primaryTeal : AppColors.mutedGrayText,
            size: 26.0,
          ),
          const SizedBox(height: 5.0),
          Text(
            label,
            style: GoogleFonts.publicSans(
              fontSize: 12.0,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.5,
              color: isSelected ? AppColors.primaryTeal : AppColors.mutedGrayText,
            ),
          ),
        ],
      ),
    );
  }
}
