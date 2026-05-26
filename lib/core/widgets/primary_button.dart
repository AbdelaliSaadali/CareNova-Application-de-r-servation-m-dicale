import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double height;
  final double borderRadius;
  final double letterSpacing;
  final double fontSize;
  final bool showArrow;
  final double arrowSize;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.height = 78.0,
    this.borderRadius = 10.0,
    this.letterSpacing = 3.0,
    this.fontSize = 19.0,
    this.showArrow = true,
    this.arrowSize = 26.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryTeal,
            AppColors.darkerTeal,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF041627).withValues(alpha: 0.08),
            blurRadius: 32.0,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: GoogleFonts.publicSans(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: letterSpacing,
                    color: Colors.white,
                  ),
                ),
                if (showArrow) ...[
                  const SizedBox(width: 8.0),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: arrowSize,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
