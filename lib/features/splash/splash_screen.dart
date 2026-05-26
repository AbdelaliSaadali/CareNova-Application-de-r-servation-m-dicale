import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/carenova_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 290.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );

    _controller.forward().then((_) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/auth-gate');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Center logo and name
          Positioned(
            top: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CareNovaLogo(
                  size: 108.0,
                  iconSizeOverride: 62.0,
                ),
                const SizedBox(height: 54.0), // Generous spacing below logo
                Text(
                  "CareNova",
                  style: AppTextStyles.appName,
                ),
              ],
            ),
          ),
          // Animated thin progress line near bottom
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.13, // 87% from top
            child: AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return Container(
                  width: 290.0,
                  height: 2.0,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(1.0),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: _progressAnimation.value,
                    height: 2.0,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(1.0),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
