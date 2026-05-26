import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/segmented_role_selector.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isPatient = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return "The email address is badly formatted.";
        case 'email-already-in-use':
          return "An account already exists for this email address.";
        case 'weak-password':
          return "The password is too weak. Please use at least 6 characters.";
        case 'operation-not-allowed':
          return "Email/password accounts are not enabled.";
        case 'network-request-failed':
          return "A network error occurred. Please check your connection.";
        default:
          return error.message ?? "Registration failed.";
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

  Future<void> _handleCreateAccount() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final role = _isPatient ? "patient" : "doctor";

    // Validations
    if (name.isEmpty) {
      _showError("Full Name is required.");
      return;
    }
    if (email.isEmpty) {
      _showError("Email Address is required.");
      return;
    }
    if (!email.contains('@')) {
      _showError("Please enter a valid email address.");
      return;
    }
    if (phone.isEmpty) {
      _showError("Phone Number is required.");
      return;
    }
    if (password.isEmpty) {
      _showError("Password is required.");
      return;
    }
    if (password.length < 6) {
      _showError("Password must be at least 6 characters.");
      return;
    }
    if (confirmPassword.isEmpty) {
      _showError("Please confirm your password.");
      return;
    }
    if (password != confirmPassword) {
      _showError("Passwords do not match.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.registerWithEmailAndPassword(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
      if (!mounted) return;
      _showSuccess("Account created successfully!");
      Navigator.of(context).pushReplacementNamed('/auth-gate');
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 36.0),
              // Brand Text "CareNova"
              Text(
                "CareNova",
                style: GoogleFonts.publicSans(
                  fontSize: 42.0,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 36.0),
              // Title
              Text(
                "Create Account",
                style: AppTextStyles.registerTitle,
              ),
              const SizedBox(height: 16.0),
              // Subtitle
              Text(
                "Begin your journey to seamless healthcare.",
                style: AppTextStyles.bodySubtitle.copyWith(
                  fontSize: 20.0,
                  height: 1.35,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 40.0),
              // Segmented selector
              SegmentedRoleSelector(
                isPatient: _isPatient,
                onRoleChanged: (val) {
                  setState(() {
                    _isPatient = val;
                  });
                },
              ),
              const SizedBox(height: 36.0),
              // Fields
              RegisterTextField(
                controller: _nameController,
                hintText: "Full Name",
                prefixIcon: LucideIcons.user,
              ),
              const SizedBox(height: 24.0),
              RegisterTextField(
                controller: _emailController,
                hintText: "Email Address",
                prefixIcon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24.0),
              RegisterTextField(
                controller: _phoneController,
                hintText: "Phone Number",
                prefixIcon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24.0),
              RegisterTextField(
                controller: _passwordController,
                hintText: "Password",
                prefixIcon: LucideIcons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 24.0),
              RegisterTextField(
                controller: _confirmPasswordController,
                hintText: "Confirm Password",
                prefixIcon: LucideIcons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 48.0),
              // Create Account CTA Button
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                        ),
                      ),
                    )
                  : PrimaryButton(
                      text: "Create Account",
                      onPressed: _handleCreateAccount,
                      height: 104.0,
                      borderRadius: 10.0,
                      letterSpacing: 4.0,
                      fontSize: 20.0,
                      arrowSize: 28.0,
                    ),
              const SizedBox(height: 48.0),
              // Footer link
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/login'),
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: GoogleFonts.publicSans(
                          fontSize: 20.0,
                          letterSpacing: 1.3,
                          color: AppColors.secondaryBodyText,
                        ),
                        children: [
                          TextSpan(
                            text: "Sign in",
                            style: GoogleFonts.publicSans(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.3,
                              color: AppColors.primaryText,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primaryText,
                              decorationThickness: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 64.0),
            ],
          ),
        ),
      ),
    );
  }
}
