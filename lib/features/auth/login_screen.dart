import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/carenova_logo.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/google_logo.dart';
import '../../core/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Translate Firebase errors to user-friendly messages
  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return "The email address is invalid.";
        case 'wrong-password':
          return "Incorrect password. Please try again.";
        case 'user-not-found':
          return "No account found with this email.";
        case 'user-disabled':
          return "This user account has been disabled.";
        case 'network-request-failed':
          return "A network error occurred. Please check your internet connection.";
        case 'too-many-requests':
          return "Too many requests. Please try again later.";
        default:
          return error.message ?? "Authentication failed.";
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
        backgroundColor: const Color(0xFFBA1A1A), // Muted dark red error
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

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Validation
    if (email.isEmpty) {
      _showError("Email address is required.");
      return;
    }
    if (!email.contains('@')) {
      _showError("Please enter a valid email address.");
      return;
    }
    if (password.isEmpty) {
      _showError("Password is required.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.signInWithEmailAndPassword(email, password);
      if (!mounted) return;
      _showSuccess("Logged in successfully!");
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

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.signInWithGoogle();
      if (!mounted) return;
      _showSuccess("Signed in with Google!");
      Navigator.of(context).pushReplacementNamed('/auth-gate');
    } catch (e) {
      if (!mounted) return;
      // Check if user cancelled
      if (e is FirebaseAuthException && e.code == 'popup-closed-by-user') {
        // user closed popup, handle silently or show short warning
        print("Google Sign-In cancelled by user.");
      } else {
        _showError(_getErrorMessage(e));
      }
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
    // Get screen height to make elements adjust responsively on small viewports
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 36.0),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Responsive top margins
                    SizedBox(height: isSmallScreen ? 16.0 : 36.0),
                    
                    // Top Logo with Glow (Scaled down for smaller screens)
                    Center(
                      child: CareNovaLogo(
                        size: isSmallScreen ? 110.0 : 150.0,
                        iconSizeOverride: isSmallScreen ? 52.0 : 68.0,
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 12.0 : 24.0),
                    
                    // Title
                    Text(
                      "Welcome Back",
                      style: AppTextStyles.authWelcomeTitle.copyWith(
                        fontSize: isSmallScreen ? 34.0 : 40.0,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    
                    // Subtitle
                    Text(
                      "Sign in to manage your care journey.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySubtitle.copyWith(
                        fontSize: isSmallScreen ? 18.0 : 20.0,
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 20.0 : 36.0),
                    
                    // Glass Card
                    GlassCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 28.0 : 36.0, 
                        vertical: isSmallScreen ? 30.0 : 36.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Email address label
                          Text(
                            "EMAIL ADDRESS",
                            style: AppTextStyles.inputLabel.copyWith(
                              fontSize: isSmallScreen ? 15.0 : 17.0,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          
                          // Email text field
                          LoginTextField(
                            controller: _emailController,
                            hintText: "Enter your email",
                            prefixIcon: LucideIcons.mail,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          SizedBox(height: isSmallScreen ? 20.0 : 32.0),
                          
                           // Password label row
                          LayoutBuilder(
                            builder: (context, passwordRowConstraints) {
                              final double maxWidth = passwordRowConstraints.maxWidth;
                              final bool isVeryNarrow = maxWidth < 280;
                              final double labelFontSize = isVeryNarrow ? 12.0 : (isSmallScreen ? 14.0 : 17.0);
                              final double labelLetterSpacing = isVeryNarrow ? 1.5 : (maxWidth < 360 ? 3.0 : 5.0);
                              
                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'PASSWORD',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.inputLabel.copyWith(
                                        fontSize: labelFontSize,
                                        letterSpacing: labelLetterSpacing,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Flexible(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: GestureDetector(
                                        onTap: () => Navigator.of(context).pushNamed('/forgot-password'),
                                        child: Text(
                                          "Forgot Password?",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.publicSans(
                                            fontSize: labelFontSize,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.primaryTeal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 8.0),
                          
                          // Password text field
                          LoginTextField(
                            controller: _passwordController,
                            hintText: "Enter your password",
                            prefixIcon: LucideIcons.lock,
                            obscureText: _obscurePassword,
                            suffixIcon: GestureDetector(
                              onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                              child: Icon(
                                _obscurePassword ? LucideIcons.eyeOff : LucideIcons.eye,
                                color: AppColors.mutedGrayText,
                                size: 26.0,
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 24.0 : 36.0),
                          
                          // Remember me row
                          GestureDetector(
                            onTap: () => setState(() => _rememberMe = !_rememberMe),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                // Custom square checkbox 34x34 (scaled for small screens)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: isSmallScreen ? 28.0 : 34.0,
                                  height: isSmallScreen ? 28.0 : 34.0,
                                  decoration: BoxDecoration(
                                    color: _rememberMe ? AppColors.primaryTeal : Colors.transparent,
                                    border: Border.all(
                                      color: _rememberMe ? AppColors.primaryTeal : AppColors.outline,
                                      width: 2.0,
                                    ),
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  child: _rememberMe
                                      ? Center(
                                          child: Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: isSmallScreen ? 16.0 : 20.0,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14.0),
                                Text(
                                  "Remember me",
                                  style: GoogleFonts.publicSans(
                                    fontSize: isSmallScreen ? 18.0 : 21.0,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 1.5,
                                    color: AppColors.secondaryBodyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 24.0 : 36.0),
                          
                          // Sign In Button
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
                                  text: "Sign In",
                                  onPressed: _handleSignIn,
                                  borderRadius: 10.0,
                                  height: isSmallScreen ? 68.0 : 78.0,
                                  fontSize: isSmallScreen ? 17.0 : 19.0,
                                  letterSpacing: 3.0,
                                ),
                          SizedBox(height: isSmallScreen ? 24.0 : 40.0),
                          
                          // Divider OR CONTINUE WITH
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  color: AppColors.divider,
                                  thickness: 1.0,
                                ),
                              ),
                              Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                                  child: Text(
                                    "OR CONTINUE WITH",
                                    style: GoogleFonts.publicSans(
                                      fontSize: isSmallScreen ? 14.0 : 16.0,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 3.0,
                                      color: AppColors.secondaryBodyText,
                                    ),
                                  ),
                                ),
                              const Expanded(
                                child: Divider(
                                  color: AppColors.divider,
                                  thickness: 1.0,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isSmallScreen ? 24.0 : 36.0),
                          
                          // Google Button
                          OutlinedButton(
                            onPressed: _isLoading ? null : _handleGoogleSignIn,
                            style: OutlinedButton.styleFrom(
                              fixedSize: Size.fromHeight(isSmallScreen ? 68.0 : 80.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9.0),
                              ),
                              side: const BorderSide(
                                color: AppColors.outlineSoft,
                                width: 1.4,
                              ),
                              backgroundColor: Colors.transparent,
                              foregroundColor: AppColors.darkText,
                              padding: EdgeInsets.zero,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GoogleLogo(size: isSmallScreen ? 22.0 : 26.0),
                                const SizedBox(width: 12.0),
                                Text(
                                  "Continue with Google",
                                  style: GoogleFonts.publicSans(
                                    fontSize: isSmallScreen ? 17.0 : 19.0,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.8,
                                    color: AppColors.darkText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Bottom Footer
                    SizedBox(height: isSmallScreen ? 24.0 : 40.0),
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RichText(
                          text: TextSpan(
                            text: "Don't have an account? ",
                            style: AppTextStyles.footerText.copyWith(
                              fontSize: isSmallScreen ? 17.0 : 19.0,
                            ),
                            children: [
                              TextSpan(
                                text: "Sign up",
                                style: AppTextStyles.footerText.copyWith(
                                  fontSize: isSmallScreen ? 17.0 : 19.0,
                                  color: AppColors.primaryTeal,
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.of(context).pushNamed('/register');
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
