import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OnboardingIndicator extends StatelessWidget {
  final int activeIndex;
  final int count;
  final Color activeColor;
  final Color inactiveColor;
  final double dotSize;
  final double activeWidth;
  final double height;
  final double spacing;

  const OnboardingIndicator({
    super.key,
    required this.activeIndex,
    this.count = 3,
    this.activeColor = AppColors.primaryText,
    this.inactiveColor = const Color(0xFFE4E2DF),
    this.dotSize = 10.0,
    this.activeWidth = 44.0,
    this.height = 10.0,
    this.spacing = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final bool isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(
            right: index == count - 1 ? 0 : spacing,
          ),
          width: isActive ? activeWidth : dotSize,
          height: isActive ? height : dotSize,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(isActive ? height / 2 : dotSize / 2),
          ),
        );
      }),
    );
  }
}
