import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/services/auth_service.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  bool _isSigningOut = false;

  Future<void> _handleSignOut() async {
    setState(() {
      _isSigningOut = true;
    });
    try {
      await AuthService.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/auth-gate', (route) => false);
      }
    } catch (e) {
      debugPrint("Sign out error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Sign out failed: ${e.toString()}"),
            backgroundColor: const Color(0xFFBA1A1A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  Stream<DocumentSnapshot?> _getProfileStream() {
    final user = AuthService.currentUser;
    if (user == null) {
      return Stream.value(null);
    }
    return FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot?>(
      stream: _getProfileStream(),
      builder: (context, snapshot) {
        Map<String, dynamic>? profileData;
        String userName = "Patient";
        
        if (snapshot.hasError) {
          final user = AuthService.currentUser;
          if (user != null && user.displayName != null) {
            userName = user.displayName!;
          }
        } else if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
          profileData = snapshot.data!.data() as Map<String, dynamic>?;
          if (profileData != null) {
            userName = profileData['name'] ?? userName;
          }
        } else {
          final user = AuthService.currentUser;
          if (user != null && user.displayName != null) {
            userName = user.displayName!;
          }
        }

        final user = AuthService.currentUser;
        final email = user?.email ?? profileData?['email'] ?? "No email provided";
        final phone = profileData?['phone'] ?? "No phone provided";
        final role = profileData?['role'] ?? "patient";
        final provider = profileData?['provider'] ?? (user?.providerData.isNotEmpty == true ? user!.providerData[0].providerId : "email");

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: _isSigningOut
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                    ),
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20.0),
                        Text(
                          "My Profile",
                          style: AppTextStyles.largeHeading.copyWith(
                            fontSize: 28.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24.0),

                        // Profile Card
                        Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: AppColors.outlineSoft, width: 1.0),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowLight,
                                blurRadius: 12.0,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 64.0,
                                height: 64.0,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F4F3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.user,
                                  color: AppColors.primaryTeal,
                                  size: 32.0,
                                ),
                              ),
                              const SizedBox(width: 18.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      userName,
                                      style: GoogleFonts.publicSans(
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      role.toUpperCase(),
                                      style: GoogleFonts.publicSans(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryTeal,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28.0),

                        Text(
                          "Account Information",
                          style: GoogleFonts.publicSans(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12.0),

                        _buildProfileInfoItem("Email Address", email, LucideIcons.mail),
                        const SizedBox(height: 12.0),
                        _buildProfileInfoItem("Phone Number", phone, LucideIcons.phone),
                        const SizedBox(height: 12.0),
                        _buildProfileInfoItem("Role / Account Type", role, LucideIcons.shield),
                        const SizedBox(height: 12.0),
                        _buildProfileInfoItem(
                          "Sign In Provider",
                          provider == "google.com" || provider == "google" ? "Google" : "Email / Password",
                          LucideIcons.key,
                        ),
                        
                        const SizedBox(height: 36.0),

                        PrimaryButton(
                          text: "Sign Out",
                          onPressed: _handleSignOut,
                          height: 56.0,
                          borderRadius: 10.0,
                          fontSize: 16.0,
                          letterSpacing: 2.0,
                          showArrow: false,
                        ),
                        const SizedBox(height: 24.0),

                        Center(
                          child: Text(
                            "CareNova Client v1.0.0",
                            style: GoogleFonts.publicSans(
                              fontSize: 13.0,
                              color: AppColors.mutedGrayText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildProfileInfoItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppColors.outlineSoft.withOpacity(0.4),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryTeal, size: 20.0),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.publicSans(
                    fontSize: 12.0,
                    color: AppColors.mutedGrayText,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  value,
                  style: GoogleFonts.publicSans(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
