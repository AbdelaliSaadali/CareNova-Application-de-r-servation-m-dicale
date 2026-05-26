import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import 'doctor_dashboard_screen.dart';
import 'doctor_schedule_screen.dart';
import 'doctor_requests_screen.dart';
import 'doctor_patients_screen.dart';
import 'doctor_profile_screen.dart';

class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  int _currentTab = 0;
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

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
              _buildNavItem(0, LucideIcons.layoutDashboard, "Dashboard"),
              _buildNavItem(1, LucideIcons.calendarDays, "Schedule"),
              _buildNavItem(2, LucideIcons.clipboardList, "Requests"),
              _buildNavItem(3, LucideIcons.users, "Patients"),
              _buildNavItem(4, LucideIcons.user, "Profile"),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('doctors').doc(_currentUid).snapshots(),
      builder: (context, profileSnapshot) {
        Map<String, dynamic> doctorData = {};
        if (profileSnapshot.hasData && profileSnapshot.data!.exists) {
          doctorData = profileSnapshot.data!.data() as Map<String, dynamic>? ?? {};
        }

        final List<Widget> pages = [
          DoctorDashboardScreen(
            doctorData: doctorData,
            onSeeAllRequests: () {
              setState(() {
                _currentTab = 2;
              });
            },
          ),
          const DoctorScheduleScreen(),
          const DoctorRequestsScreen(),
          const DoctorPatientsScreen(),
          DoctorProfileScreen(doctorData: doctorData),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: _buildBottomNav(),
          body: SafeArea(
            child: IndexedStack(
              index: _currentTab,
              children: pages,
            ),
          ),
        );
      },
    );
  }
}
