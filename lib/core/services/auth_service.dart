import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService._();

  // Initialize service settings
  static void initialize({required bool isConfigured}) {
    if (isConfigured) {
      try {
        GoogleSignIn.instance.initialize();
      } catch (e) {
        print("GoogleSignIn.instance.initialize failed on startup: $e");
      }
    }
  }

  // 1. currentUser getter
  static User? get currentUser {
    return FirebaseAuth.instance.currentUser;
  }

  // 2. authStateChanges stream
  static Stream<User?> get authStateChanges {
    return FirebaseAuth.instance.authStateChanges();
  }

  // 3. Sign In with Email and Password
  static Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    return await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // 4. Register with Email and Password
  static Future<UserCredential> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name);
      
      final normRole = role.trim().toLowerCase();
      // Save profile in Firestore
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'phone': phone,
          'role': normRole,
          'provider': 'email',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        if (normRole == 'doctor') {
          await FirebaseFirestore.instance.collection('doctors').doc(user.uid).set({
            'uid': user.uid,
            'name': name,
            'email': email,
            'phone': phone,
            'specialty': 'General Doctor',
            'clinicName': 'CareNova Clinic',
            'location': 'Casablanca',
            'address': 'Casablanca, Morocco',
            'latitude': 33.5731,
            'longitude': -7.5898,
            'rating': 4.8,
            'reviewsCount': 0,
            'experienceYears': 1,
            'consultationFee': 200,
            'availableToday': true,
            'nextAvailableSlot': 'Today, 16:00',
            'bio': 'General healthcare practitioner available for appointments.',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await FirebaseFirestore.instance.collection('patients').doc(user.uid).set({
            'uid': user.uid,
            'name': name,
            'email': email,
            'phone': phone,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (firestoreError) {
        print("Firestore profile save skipped or failed: $firestoreError");
      }
    }
    return credential;
  }

  // 5. Sign In with Google
  static Future<UserCredential?> signInWithGoogle() async {
    await GoogleSignIn.instance.initialize();
    final googleUser = await GoogleSignIn.instance.authenticate();
    
    final googleAuth = googleUser.authentication;
    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
    final User? user = userCredential.user;

    if (user != null) {
      try {
        final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
        final doc = await userDocRef.get();
        if (!doc.exists) {
          await userDocRef.set({
            'uid': user.uid,
            'name': user.displayName ?? 'Google User',
            'email': user.email ?? '',
            'phone': '',
            'role': 'patient',
            'provider': 'google',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          await FirebaseFirestore.instance.collection('patients').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? 'Google User',
            'email': user.email ?? '',
            'phone': '',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (firestoreError) {
        print("Firestore check/save skipped or failed: $firestoreError");
      }
    }
    return userCredential;
  }

  // 6. Send Password Reset Email
  static Future<void> sendPasswordResetEmail(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  // 7. Sign Out
  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      print("GoogleSignIn.instance.signOut failed: $e");
    }
  }
}
