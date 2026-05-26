import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'login_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../patient/patient_shell.dart';
import '../doctor/doctor_shell.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/carenova_logo.dart';
import '../../core/services/firestore_error_helper.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<User?>? _authSubscription;
  User? _currentUser;
  bool _isLoading = true;
  bool _isOnboardingSeen = false;
  String? _userRole;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkOnboardingAndSubscribe();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkOnboardingAndSubscribe() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _isOnboardingSeen = prefs.getBool('onboardingSeen') ?? false;
    } catch (e) {
      print("Error loading SharedPreferences: $e");
    }

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (mounted) {
        setState(() {
          _currentUser = user;
          _errorMessage = null;
        });
        if (user != null) {
          _fetchUserRole(user.uid);
        } else {
          setState(() {
            _isLoading = false;
            _userRole = null;
          });
        }
      }
    });
  }

  Future<void> _fetchUserRole(String uid) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Exponential backoff retry: 3 attempts with 500ms, 1000ms, 2000ms delays
    const delays = [500, 1000, 2000];
    Exception? lastException;

    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get()
            .timeout(const Duration(seconds: 8));
        if (!mounted) return;

        if (!userDoc.exists) {
          // Handle missing document - likely Google Auth first time
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            // Initialize default patient profile
            await FirebaseFirestore.instance.collection('users').doc(uid).set({
              'uid': uid,
              'name': user.displayName ?? 'Google User',
              'email': user.email ?? '',
              'phone': '',
              'role': 'patient',
              'provider': 'google',
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
            await FirebaseFirestore.instance.collection('patients').doc(uid).set({
              'uid': uid,
              'name': user.displayName ?? 'Google User',
              'email': user.email ?? '',
              'phone': '',
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
            // Cache the role
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('cachedRole_$uid', 'patient');
            FirestoreErrorHelper.isOfflineMode = false;
            FirestoreErrorHelper.lastErrorMsg = null;
            if (mounted) {
              setState(() {
                _userRole = 'patient';
                _isLoading = false;
              });
            }
          } else {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _errorMessage = "User session expired.";
              });
            }
          }
          return;
        } else {
          final data = userDoc.data();
          String? role = data?['role'];
          if (role == null || role.isEmpty) {
            role = 'patient';
            await FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .update({'role': 'patient'});
            final patientDoc = await FirebaseFirestore.instance
                .collection('patients')
                .doc(uid)
                .get();
            if (!patientDoc.exists) {
              await FirebaseFirestore.instance.collection('patients').doc(uid).set({
                'uid': uid,
                'name': data?['name'] ?? 'User',
                'email': data?['email'] ?? '',
                'phone': data?['phone'] ?? '',
                'createdAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          }
          // Cache the role locally for offline resilience
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('cachedRole_$uid', role);
          FirestoreErrorHelper.isOfflineMode = false;
          FirestoreErrorHelper.lastErrorMsg = null;
          if (mounted) {
            setState(() {
              _userRole = role;
              _isLoading = false;
            });
          }
          return; // Success — exit the retry loop
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (attempt < 2) {
          await Future.delayed(Duration(milliseconds: delays[attempt]));
        }
      }
    }

    // All 3 attempts failed — try SharedPreferences cache before showing error
    if (!mounted) return;
    String? cachedRole;
    try {
      final prefs = await SharedPreferences.getInstance();
      cachedRole = prefs.getString('cachedRole_$uid');
    } catch (_) {}

    FirestoreErrorHelper.isOfflineMode = true;
    FirestoreErrorHelper.lastErrorMsg = lastException?.toString() ?? 'Firestore disabled or unavailable';

    if (cachedRole != null && cachedRole.isNotEmpty) {
      setState(() {
        _userRole = cachedRole;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      // Default to PatientShell if no cached role exists
      setState(() {
        _userRole = 'patient';
        _isLoading = false;
        _errorMessage = null;
      });
    }
  }

  Future<void> _handleSignOut() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print("Error signing out: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _currentUser = null;
          _userRole = null;
          _errorMessage = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const PremiumLoadingScreen();
    }

    if (_errorMessage != null) {
      return CleanErrorScreen(
        errorMessage: _errorMessage!,
        onRetry: () {
          if (_currentUser != null) {
            _fetchUserRole(_currentUser!.uid);
          } else {
            _checkOnboardingAndSubscribe();
          }
        },
        onSignOut: _handleSignOut,
      );
    }

    if (_currentUser == null) {
      return _isOnboardingSeen ? const LoginScreen() : const OnboardingScreen();
    }

    Widget shell;
    if (_userRole == 'doctor') {
      shell = const DoctorShell();
    } else {
      shell = const PatientShell();
    }

    return FirestoreErrorHelper.wrapWithOfflineBanner(context, shell);
  }
}

class PremiumLoadingScreen extends StatelessWidget {
  const PremiumLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CareNovaLogo(
              size: 110.0,
              iconSizeOverride: 54.0,
            ),
            const SizedBox(height: 36.0),
            Text(
              "CareNova",
              style: GoogleFonts.publicSans(
                fontSize: 26.0,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              "Loading medical workspace...",
              style: GoogleFonts.publicSans(
                fontSize: 16.0,
                color: AppColors.secondaryBodyText,
              ),
            ),
            const SizedBox(height: 48.0),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
              strokeWidth: 3.0,
            ),
          ],
        ),
      ),
    );
  }
}

class CleanErrorScreen extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  const CleanErrorScreen({
    super.key,
    required this.errorMessage,
    required this.onRetry,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.alertOctagon,
                color: Color(0xFFBA1A1A),
                size: 64.0,
              ),
              const SizedBox(height: 24.0),
              Text(
                "Connection Error",
                style: GoogleFonts.publicSans(
                  fontSize: 26.0,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 12.0),
              Text(
                "We encountered a problem checking your account settings. Please ensure you are connected to the internet.",
                textAlign: TextAlign.center,
                style: GoogleFonts.publicSans(
                  fontSize: 16.0,
                  color: AppColors.secondaryBodyText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16.0),
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2F2),
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: const Color(0xFFFFD1D1)),
                ),
                child: Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13.0,
                    color: Color(0xFFBA1A1A),
                  ),
                ),
              ),
              const SizedBox(height: 36.0),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onSignOut,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        side: const BorderSide(color: AppColors.outline),
                      ),
                      child: Text(
                        "Sign Out",
                        style: GoogleFonts.publicSans(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onRetry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Retry",
                        style: GoogleFonts.publicSans(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
