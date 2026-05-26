import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class LoginTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;

  const LoginTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 320;
        final double h = compact ? 68.0 : 88.0;
        final double fs = compact ? 17.0 : 21.0;
        return Container(
          height: h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: EdgeInsets.symmetric(horizontal: compact ? 16.0 : 26.0),
          child: Center(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              style: GoogleFonts.publicSans(
                fontSize: fs,
                fontWeight: FontWeight.w400,
                letterSpacing: 1.0,
                color: AppColors.darkText,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hintText,
                hintStyle: GoogleFonts.publicSans(
                  fontSize: fs,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.0,
                  color: const Color(0xFFB9BDC4),
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.only(right: compact ? 10.0 : 18.0),
                  child: Icon(
                    prefixIcon,
                    color: AppColors.mutedGrayText,
                    size: compact ? 24.0 : 33.0,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: compact ? 24.0 : 33.0,
                  minHeight: compact ? 24.0 : 33.0,
                ),
                suffixIcon: suffixIcon,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        );
      },
    );
  }
}

class RegisterTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType keyboardType;

  const RegisterTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 320;
        final double h = compact ? 78.0 : 106.0;
        final double inputH = compact ? 56.0 : 74.0;
        final double fs = compact ? 17.0 : 23.0;
        final double iconColW = compact ? 56.0 : 88.0;
        final double iconSize = compact ? 24.0 : 31.0;

        return Container(
          height: h,
          decoration: BoxDecoration(
            color: AppColors.divider, // Gray container background #E4E2DF
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Row(
            children: [
              // Left icon column
              SizedBox(
                width: iconColW,
                height: h,
                child: Center(
                  child: Icon(
                    prefixIcon,
                    color: const Color(0xFF55585C),
                    size: iconSize,
                  ),
                ),
              ),
              // Right text input area
              Expanded(
                child: Container(
                  height: inputH,
                  margin: EdgeInsets.only(right: compact ? 10.0 : 16.0),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.outline,
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12.0 : 24.0),
                  child: Center(
                    child: TextField(
                      controller: controller,
                      obscureText: obscureText,
                      keyboardType: keyboardType,
                      style: GoogleFonts.publicSans(
                        fontSize: fs,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 1.2,
                        color: AppColors.darkText,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: hintText,
                        hintStyle: GoogleFonts.publicSans(
                          fontSize: fs,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1.2,
                          color: AppColors.darkText,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
