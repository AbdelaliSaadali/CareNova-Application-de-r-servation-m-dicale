import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_radius.dart';
import '../../core/widgets/onboarding_indicator.dart';
import '../../core/widgets/primary_button.dart';

class OnboardingPage extends StatelessWidget {
  final int pageIndex;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingPage({
    super.key,
    required this.pageIndex,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    if (pageIndex == 0) {
      return _buildPage1(context);
    } else if (pageIndex == 1) {
      return _buildPage2(context);
    } else {
      return _buildPage3(context);
    }
  }

  // --- PAGE 1: Confidence ---
  Widget _buildPage1(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSmallScreen = screenHeight < 800;

    return Scaffold(
      backgroundColor: const Color(0xFF2E423F),
      body: Stack(
        children: [
          // Top Abstract Wave & Pedestal (takes ~50-58% depending on screen)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * (isSmallScreen ? 0.48 : 0.58),
            child: CustomPaint(
              painter: _Page1ArtPainter(isSmall: isSmallScreen),
            ),
          ),
          // Bottom Sheet
          Positioned(
            top: screenHeight * (isSmallScreen ? 0.42 : 0.51),
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.heroOnboardingPage1),
                  topRight: Radius.circular(AppRadius.heroOnboardingPage1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0C041627),
                    blurRadius: 24.0,
                    offset: Offset(0, -8),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                bottom: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top drag handle area
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(top: 16.0, bottom: 12.0),
                          width: 90.0,
                          height: 8.0,
                          decoration: BoxDecoration(
                            color: AppColors.inputSurfaceAlternative,
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                        ),
                      ),
                      // Text content area (scrollable to prevent overflow)
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Find the right doctor\nwith confidence",
                                style: AppTextStyles.largeHeading.copyWith(
                                  fontSize: isSmallScreen ? 28.0 : 34.0,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              Text(
                                "Search by specialty, location, availability,\nand reviews.",
                                style: AppTextStyles.bodySubtitle.copyWith(
                                  fontSize: isSmallScreen ? 17.0 : 19.0,
                                ),
                              ),
                              const SizedBox(height: 16.0),
                            ],
                          ),
                        ),
                      ),
                      // Bottom row controls (fixed at bottom)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24.0, top: 8.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double availableWidth = constraints.maxWidth;
                            final bool compact = availableWidth < 350;
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                OnboardingIndicator(
                                  activeIndex: 0,
                                  activeColor: AppColors.primaryText,
                                  dotSize: compact ? 8.0 : 10.0,
                                  activeWidth: compact ? 30.0 : 44.0,
                                  height: 10.0,
                                  spacing: compact ? 8.0 : 14.0,
                                ),
                                const SizedBox(width: 8.0),
                                Flexible(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: onSkip,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            "Skip",
                                            style: GoogleFonts.publicSans(
                                              fontSize: compact ? 14.0 : (isSmallScreen ? 16.0 : 18.0),
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: compact ? 1.5 : 3.0,
                                              color: AppColors.secondaryBodyText,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: compact ? 10.0 : 20.0),
                                      SizedBox(
                                        width: compact ? 110.0 : (isSmallScreen ? 140.0 : 170.0),
                                        child: PrimaryButton(
                                          text: "Next",
                                          fontSize: compact ? 14.0 : (isSmallScreen ? 16.0 : 18.0),
                                          height: compact ? 56.0 : (isSmallScreen ? 68.0 : 76.0),
                                          borderRadius: AppRadius.buttonOnboarding,
                                          letterSpacing: compact ? 2.0 : 4.0,
                                          onPressed: onNext,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- PAGE 2: Book in Seconds ---
  Widget _buildPage2(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSmallScreen = screenHeight < 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            children: [
              // Top bar with Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: GestureDetector(
                    onTap: onSkip,
                    child: Text(
                      "Skip",
                      style: GoogleFonts.publicSans(
                        fontSize: isSmallScreen ? 16.0 : 18.0,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4.0,
                        color: AppColors.secondaryBodyText,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: isSmallScreen ? 12.0 : 32.0),
              
              // Hero card container with FittedBox phone mockup
              Expanded(
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: isSmallScreen ? 260.0 : 360.0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.heroOnboardingPage2),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFDFBF8),
                        Color(0xFFF4F1ED),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF041627).withValues(alpha: 0.04),
                        blurRadius: 32.0,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.heroOnboardingPage2),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.0),
                          child: PhoneMockupWidget(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: isSmallScreen ? 20.0 : 40.0),
              
              // Centered Indicator
              OnboardingIndicator(
                activeIndex: 1,
                activeColor: AppColors.primaryTeal,
                dotSize: isSmallScreen ? 10.0 : 12.0,
                activeWidth: isSmallScreen ? 36.0 : 45.0,
                height: isSmallScreen ? 10.0 : 12.0,
                spacing: isSmallScreen ? 12.0 : 16.0,
              ),
              SizedBox(height: isSmallScreen ? 20.0 : 40.0),
              
              // Title and Subtitle
              Text(
                "Book in seconds",
                style: AppTextStyles.largeHeading.copyWith(
                  fontSize: isSmallScreen ? 30.0 : 36.0,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12.0),
              Text(
                "Select your doctor, time slot, and visit type\nwith a smooth flow.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySubtitle.copyWith(
                  fontSize: isSmallScreen ? 17.0 : 20.0,
                  height: 1.5,
                  letterSpacing: 1.6,
                ),
              ),
              SizedBox(height: isSmallScreen ? 24.0 : 48.0),
              
              // CTA Button at the bottom
              PrimaryButton(
                text: "Next",
                height: isSmallScreen ? 76.0 : 84.0,
                borderRadius: AppRadius.buttonOnboarding,
                letterSpacing: 4.0,
                onPressed: onNext,
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  // --- PAGE 3: Stay on Track ---
  Widget _buildPage3(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSmallScreen = screenHeight < 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            children: [
              const SizedBox(height: 24.0),
              
              // Hero card container with overlay notification cards
              Expanded(
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: isSmallScreen ? 260.0 : 360.0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.heroOnboardingPage3),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF5A6F6C),
                        Color(0xFFD4DDD9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                ),
              ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Decorative background shapes
                      Positioned(
                        top: -40,
                        right: -20,
                        child: Container(
                          width: isSmallScreen ? 120 : 180,
                          height: isSmallScreen ? 120 : 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      // Notification card 1: Upcoming appointment
                      Positioned(
                        top: isSmallScreen ? 24.0 : 60.0,
                        left: 20.0,
                        right: 20.0,
                        child: _buildNotificationCard(
                          icon: LucideIcons.calendarClock,
                          title: "Upcoming Appointment",
                          subtitle: "Dr. Hayes - Tomorrow, 10:00 AM",
                          isSmall: isSmallScreen,
                        ),
                      ),
                      // Notification card 2: Time to leave
                      Positioned(
                        top: isSmallScreen ? 134.0 : 180.0,
                        left: 20.0,
                        right: 20.0,
                        child: _buildNotificationCard(
                          icon: LucideIcons.car,
                          title: "Time to leave",
                          subtitle: "Traffic is light. 15 min drive.",
                          isSmall: isSmallScreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: isSmallScreen ? 24.0 : 48.0),
              
              // Centered title & subtitle
              Text(
                "Stay on track with\nreminders",
                textAlign: TextAlign.center,
                style: AppTextStyles.largeHeading.copyWith(
                  fontSize: isSmallScreen ? 28.0 : 34.0,
                  fontWeight: FontWeight.w500,
                  height: 1.28,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12.0),
              Text(
                "Get timely alerts, directions, and\nappointment updates.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySubtitle.copyWith(
                  fontSize: isSmallScreen ? 17.0 : 20.0,
                  height: 1.6,
                  letterSpacing: 1.6,
                ),
              ),
              SizedBox(height: isSmallScreen ? 24.0 : 40.0),
              
              // Centered Indicator
              OnboardingIndicator(
                activeIndex: 2,
                activeColor: AppColors.primaryTeal,
                dotSize: isSmallScreen ? 10.0 : 12.0,
                activeWidth: isSmallScreen ? 36.0 : 45.0,
                height: isSmallScreen ? 10.0 : 12.0,
                spacing: isSmallScreen ? 12.0 : 16.0,
              ),
              Spacer(),
              
              // CTA Button at the bottom
              PrimaryButton(
                text: "Get Started",
                height: isSmallScreen ? 76.0 : 84.0,
                borderRadius: AppRadius.buttonOnboarding,
                letterSpacing: 4.0,
                onPressed: onNext,
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSmall,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: EdgeInsets.all(isSmall ? 10.0 : 16.0),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.70),
            borderRadius: BorderRadius.circular(18.0),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              // Icon Circle background
              Container(
                width: isSmall ? 40.0 : 54.0,
                height: isSmall ? 40.0 : 54.0,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE9EFEC),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: AppColors.primaryTeal,
                    size: isSmall ? 18.0 : 24.0,
                  ),
                ),
              ),
              SizedBox(width: isSmall ? 10.0 : 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.publicSans(
                        fontSize: isSmall ? 15.0 : 18.0,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      subtitle,
                      style: GoogleFonts.publicSans(
                        fontSize: isSmall ? 13.0 : 15.0,
                        color: AppColors.secondaryBodyText,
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

// --- Page 1 Abstract Art CustomPainter ---
class _Page1ArtPainter extends CustomPainter {
  final bool isSmall;
  _Page1ArtPainter({required this.isSmall});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Fill background
    final bgPaint = Paint()..color = const Color(0xFF2E423F);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Draw outline circle
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.3),
      size.width * (isSmall ? 0.35 : 0.45),
      circlePaint,
    );

    // 3. Draw glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF346665).withValues(alpha: 0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.7, size.height * 0.25),
          radius: size.width * 0.35,
        ),
      );
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.25), size.width * 0.35, glowPaint);

    // 4. Draw ivory wave
    final wavePath = Path();
    wavePath.moveTo(0, size.height * (isSmall ? 0.5 : 0.4));
    wavePath.cubicTo(
      size.width * 0.3,
      size.height * (isSmall ? 0.3 : 0.2),
      size.width * 0.6,
      size.height * (isSmall ? 0.65 : 0.55),
      size.width,
      size.height * (isSmall ? 0.48 : 0.38),
    );
    wavePath.lineTo(size.width, size.height);
    wavePath.lineTo(0, size.height);
    wavePath.close();

    final wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFBFAF7),
          Color(0xFFE4E0D8),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.2, size.width, size.height * 0.8),
      );
    
    canvas.drawPath(wavePath, wavePaint);

    // 5. Pedestal
    final pedestalPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFCFAF7),
          Color(0xFFDBD7CE),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(size.width * 0.15, size.height * 0.65, size.width * 0.7, size.height * 0.35),
      );

    final pedestalRect1 = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * (isSmall ? 0.88 : 0.85)),
      width: size.width * (isSmall ? 0.55 : 0.65),
      height: isSmall ? 40.0 : 60.0,
    );
    canvas.drawOval(pedestalRect1, pedestalPaint);

    final pedestalOutlinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawOval(pedestalRect1, pedestalOutlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Page 2 Phone Mockup Widget ---
class PhoneMockupWidget extends StatelessWidget {
  const PhoneMockupWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180.0,
      height: 310.0,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1C1A),
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(
          color: const Color(0xFF384E4B),
          width: 3.5,
        ),
      ),
      padding: const EdgeInsets.all(5.0),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: Column(
          children: [
            // Notch
            Container(
              width: 60.0,
              height: 12.0,
              decoration: const BoxDecoration(
                color: Color(0xFF0D1C1A),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8.0),
                  bottomRight: Radius.circular(8.0),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            // Mock App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.arrow_back_ios_new, size: 12.0, color: AppColors.primaryTeal),
                  Text(
                    "Doctor Profile",
                    style: GoogleFonts.publicSans(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  Icon(Icons.more_vert, size: 14.0, color: AppColors.primaryTeal),
                ],
              ),
            ),
            const SizedBox(height: 12.0),
            // Doctor Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.0),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFE5ECE9),
                    ),
                    child: const Icon(
                      LucideIcons.user,
                      size: 16.0,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60.0,
                          height: 6.0,
                          decoration: BoxDecoration(
                            color: AppColors.primaryText,
                            borderRadius: BorderRadius.circular(3.0),
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Container(
                          width: 40.0,
                          height: 4.0,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBodyText,
                            borderRadius: BorderRadius.circular(2.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12.0),
            // Mock slots list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                itemCount: 4,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Container(
                    height: 28.0,
                    margin: const EdgeInsets.only(bottom: 6.0),
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.calendar, size: 10.0, color: AppColors.mutedGrayText),
                        const SizedBox(width: 6.0),
                        Container(
                          width: 45.0,
                          height: 5.0,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBodyText.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 25.0,
                          height: 12.0,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F3F2),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 12.0,
                            height: 3.0,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              width: 60.0,
              height: 3.0,
              margin: const EdgeInsets.only(bottom: 5.0),
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
