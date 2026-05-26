import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/patient/patient_shell.dart';
import 'features/auth/auth_gate.dart';
import 'features/doctor/doctor_shell.dart';
import 'features/patient/doctors_screen.dart';
import 'features/patient/doctor_details_screen.dart';
import 'features/appointments/appointment_booking_screen.dart';
import 'features/appointments/booking_confirmation_screen.dart';
import 'features/appointments/appointments_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/maps/map_screen.dart';

class CareNovaApp extends StatelessWidget {
  const CareNovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareNova',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth-gate': (context) => const AuthGate(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/home': (context) => const PatientShell(),
        '/doctor-dashboard': (context) => const DoctorShell(),
        '/patient-doctors': (context) => const DoctorsScreen(),
        '/doctor-details': (context) => const DoctorDetailsScreen(),
        '/appointment-booking': (context) => const AppointmentBookingScreen(),
        '/booking-confirmation': (context) => const BookingConfirmationScreen(),
        '/appointments-list': (context) => const AppointmentsScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/map-clinics': (context) => const MapScreen(),
      },
    );
  }
}
