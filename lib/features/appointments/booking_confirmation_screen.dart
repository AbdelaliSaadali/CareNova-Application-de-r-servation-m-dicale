import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key});

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve appointment data
    final appt = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final docName = appt['doctorName'] ?? 'Doctor';
    final specialty = appt['specialty'] ?? 'General Doctor';
    final date = appt['date'] ?? '';
    final time = appt['time'] ?? '';
    final visitType = appt['visitType'] ?? 'In Clinic';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Animated Success Circle
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 110.0,
                  height: 110.0,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      LucideIcons.checkCircle2,
                      color: AppColors.primaryTeal,
                      size: 64.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36.0),

              // Title and Subtitle with Fade transition
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Text(
                      "Appointment Requested",
                      style: AppTextStyles.largeHeading.copyWith(
                        fontSize: 26.0,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12.0),
                    Text(
                      "Your request has been submitted. The doctor will review and confirm your slot.",
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.secondaryBodyText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48.0),

              // Appointment Card Detail with Fade transition
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: AppColors.outlineSoft),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowLight,
                        blurRadius: 10.0,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44.0,
                            height: 44.0,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE5ECE9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              LucideIcons.user,
                              color: AppColors.primaryTeal,
                              size: 20.0,
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  docName,
                                  style: GoogleFonts.publicSans(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Text(
                                  specialty,
                                  style: GoogleFonts.publicSans(
                                    fontSize: 13.0,
                                    color: AppColors.secondaryBodyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24.0, color: AppColors.divider),
                      
                      // Date Row
                      Row(
                        children: [
                          const Icon(LucideIcons.calendar, size: 18.0, color: AppColors.primaryTeal),
                          const SizedBox(width: 10.0),
                          Text(
                            date,
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const Spacer(),
                          const Icon(LucideIcons.clock, size: 18.0, color: AppColors.primaryTeal),
                          const SizedBox(width: 10.0),
                          Text(
                            time,
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),
                      
                      // Type Row
                      Row(
                        children: [
                          const Icon(LucideIcons.video, size: 18.0, color: AppColors.primaryTeal),
                          const SizedBox(width: 10.0),
                          Text(
                            "Type: $visitType",
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Action buttons with fade transition
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to AuthGate to route correctly (Patient Home with Appointments tab selected)
                        // Or navigate to /home directly, then set tab index if needed
                        Navigator.pushNamedAndRemoveUntil(context, '/auth-gate', (route) => false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 58.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Go to Dashboard",
                        style: GoogleFonts.publicSans(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextButton(
                      onPressed: () {
                        // Redirect to Appointments list screen
                        // Since AuthGate defaults to PatientHomeScreen, we can navigate there and push the AppointmentsScreen,
                        // or go to AuthGate and let user navigate.
                        Navigator.pushNamedAndRemoveUntil(context, '/auth-gate', (route) => false);
                      },
                      child: Text(
                        "View All Appointments",
                        style: GoogleFonts.publicSans(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
