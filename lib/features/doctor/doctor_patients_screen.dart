import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DoctorPatientsScreen extends StatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  State<DoctorPatientsScreen> createState() => _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends State<DoctorPatientsScreen> {
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: _currentUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final Map<String, Map<String, dynamic>> patients = {};

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final pId = data['patientId'] as String?;
          final pName = data['patientName'] as String?;
          final pEmail = data['patientEmail'] ?? '';
          if (pId != null && pName != null) {
            patients[pId] = {
              'name': pName,
              'email': pEmail,
              'lastVisit': data['date'] ?? '',
            };
          }
        }

        final patientList = patients.values.toList();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20.0),
              Text(
                "My Patients",
                style: AppTextStyles.largeHeading.copyWith(fontSize: 26.0),
              ),
              Text(
                "List of patients who have scheduled with you",
                style: GoogleFonts.publicSans(fontSize: 14.0, color: AppColors.secondaryBodyText),
              ),
              const SizedBox(height: 20.0),

              if (patientList.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      "No patient records found",
                      style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: patientList.length,
                    itemBuilder: (context, index) {
                      final pat = patientList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: AppColors.outlineSoft),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22.0,
                              backgroundColor: AppColors.divider,
                              child: const Icon(LucideIcons.user, color: AppColors.secondaryBodyText),
                            ),
                            const SizedBox(width: 16.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pat['name'],
                                    style: GoogleFonts.publicSans(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  if (pat['email'].isNotEmpty)
                                    Text(
                                      pat['email'],
                                      style: GoogleFonts.publicSans(
                                        fontSize: 13.0,
                                        color: AppColors.mutedGrayText,
                                      ),
                                    ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    "Last Appointment: ${pat['lastVisit']}",
                                    style: GoogleFonts.publicSans(
                                      fontSize: 12.0,
                                      color: AppColors.primaryTeal,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
