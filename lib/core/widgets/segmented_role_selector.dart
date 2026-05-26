import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class SegmentedRoleSelector extends StatelessWidget {
  final bool isPatient;
  final ValueChanged<bool> onRoleChanged;

  const SegmentedRoleSelector({
    super.key,
    required this.isPatient,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 103.0,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.divider, // Background #E4E2DF
        borderRadius: BorderRadius.circular(12.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double totalWidth = constraints.maxWidth;
          final double indicatorWidth = (totalWidth / 2) - 8.0;

          return Stack(
            children: [
              // Sliding white/ivory indicator
              AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                alignment: isPatient ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  width: indicatorWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7.0),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF041627).withValues(alpha: 0.08),
                        blurRadius: 8.0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              // Interactive tabs
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onRoleChanged(true),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          "Patient",
                          style: GoogleFonts.publicSans(
                            fontSize: 20.0,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                            color: isPatient ? AppColors.primaryText : AppColors.secondaryBodyText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onRoleChanged(false),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          "Doctor",
                          style: GoogleFonts.publicSans(
                            fontSize: 20.0,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                            color: !isPatient ? AppColors.primaryText : AppColors.secondaryBodyText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
