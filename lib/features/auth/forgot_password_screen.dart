import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/carenova_logo.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return "The email address is badly formatted.";
        case 'user-not-found':
          return "No account found with this email address.";
        case 'network-request-failed':
          return "A network error occurred. Please check your connection.";
        default:
          return error.message ?? "Failed to send reset link.";
      }
    }
    return error.toString();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.alertTriangle, color: Colors.white),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.publicSans(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFBA1A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.checkCircle2, color: Colors.white),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.publicSans(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      ),
    );
  }

  Future<void> _handleSendLink() async {
    final email = _emailController.text.trim();

    // Validation
    if (email.isEmpty) {
      _showError("Email Address is required.");
      return;
    }
    if (!email.contains('@')) {
      _showError("Please enter a valid email address.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.sendPasswordResetEmail(email);
      if (!mounted) return;
      _showSuccess("Password reset email sent.");
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _showError(_getErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: isSmallScreen ? 12.0 : 24.0),
              // Back Button
              IconButton(
                icon: const Icon(
                  LucideIcons.arrowLeft,
                  color: AppColors.primaryText,
                  size: 28.0,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              SizedBox(height: isSmallScreen ? 8.0 : 12.0),
              // Logo
              Center(
                child: CareNovaLogo(
                  size: isSmallScreen ? 100.0 : 130.0,
                  iconSizeOverride: isSmallScreen ? 48.0 : 64.0,
                ),
              ),
              SizedBox(height: isSmallScreen ? 16.0 : 24.0),
              // Titles
              Center(
                child: Text(
                  "Reset Password",
                  style: AppTextStyles.authWelcomeTitle.copyWith(
                    fontSize: isSmallScreen ? 30.0 : 36.0,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    "Enter your email address to receive a secure password reset link.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySubtitle.copyWith(
                      fontSize: isSmallScreen ? 16.0 : 18.0,
                    ),
                  ),
                ),
              ),
              SizedBox(height: isSmallScreen ? 24.0 : 48.0),
              // Card containing email field & CTA
              GlassCard(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 28.0 : 36.0,
                  vertical: isSmallScreen ? 30.0 : 36.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "EMAIL ADDRESS",
                      style: AppTextStyles.inputLabel.copyWith(
                        fontSize: isSmallScreen ? 15.0 : 17.0,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    LoginTextField(
                      controller: _emailController,
                      hintText: "Enter your email",
                      prefixIcon: LucideIcons.mail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: isSmallScreen ? 32.0 : 48.0),
                    _isLoading
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                              ),
                            ),
                          )
                        : PrimaryButton(
                            text: "Send Reset Link",
                            onPressed: _handleSendLink,
                            borderRadius: 10.0,
                            height: isSmallScreen ? 68.0 : 78.0,
                            fontSize: isSmallScreen ? 17.0 : 19.0,
                            letterSpacing: 2.5,
                            showArrow: false,
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 48.0),
            ],
          ),
        ),
      ),
    );
  }
}
