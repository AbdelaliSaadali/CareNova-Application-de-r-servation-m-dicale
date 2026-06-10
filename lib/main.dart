import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'core/services/auth_service.dart';
import 'core/services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Warning: Could not load .env file: $e");
  }

  bool isConfigured = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isConfigured = true;
    print("Firebase successfully initialized.");
  } catch (firebaseInitError) {
    print(
      "Firebase failed to initialize (DefaultFirebaseOptions is not fully configured yet). "
      "Running app in unconfigured mode. Error detail: $firebaseInitError"
    );
  }

  // Initialize AuthService with real configurations
  AuthService.initialize(isConfigured: isConfigured);

  // Initialize Notification Service
  await NotificationService.initialize();

  runApp(const CareNovaApp());
}
