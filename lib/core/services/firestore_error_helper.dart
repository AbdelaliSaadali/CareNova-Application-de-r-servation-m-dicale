import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

class FirestoreErrorHelper {
  static bool isOfflineMode = false;
  static String? lastErrorMsg;

  static bool isFirestoreDisabled(dynamic error) {
    if (error == null) return false;
    final String errorStr = error.toString().toLowerCase();
    
    // Check for FirebaseException specifically
    if (error is FirebaseException) {
      final code = error.code;
      final msg = error.message?.toLowerCase() ?? '';
      if (code == 'permission-denied' || code == 'unavailable') {
        if (msg.contains('cloud firestore api has not been used') ||
            msg.contains('disabled') ||
            msg.contains('not enabled') ||
            msg.contains('project') ||
            msg.contains('firestore') ||
            msg.contains('api')) {
          return true;
        }
      }
    }
    
    // General check on string representation
    if ((errorStr.contains('permission-denied') || errorStr.contains('unavailable') || errorStr.contains('permission_denied')) &&
        (errorStr.contains('cloud firestore api has not been used') ||
         errorStr.contains('disabled') ||
         errorStr.contains('not enabled') ||
         errorStr.contains('firestore') ||
         errorStr.contains('api'))) {
      return true;
    }
    return false;
  }

  static String getFriendlyErrorMessage(dynamic error) {
    if (isFirestoreDisabled(error)) {
      return "Firestore Database is not enabled. Open Firebase Console → Firestore Database → Create database, then retry.";
    }
    if (error is FirebaseException) {
      return error.message ?? error.toString();
    }
    return error.toString();
  }

  // A helper method to wrap any widget with the offline banner if needed
  static Widget wrapWithOfflineBanner(BuildContext context, Widget child) {
    if (!isOfflineMode) return child;
    final String msg = (lastErrorMsg != null && isFirestoreDisabled(lastErrorMsg))
        ? "Firestore Database is not enabled. Open Firebase Console → Firestore Database → Create database, then retry."
        : "Using offline mode. Firestore is unavailable.";
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: const Color(0xFFFFF2CC), // Light warning yellow
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.alertTriangle,
                  color: Color(0xFFB78700), // Dark warning yellow/orange
                  size: 18.0,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    msg,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.publicSans(
                      color: const Color(0xFFB78700),
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
