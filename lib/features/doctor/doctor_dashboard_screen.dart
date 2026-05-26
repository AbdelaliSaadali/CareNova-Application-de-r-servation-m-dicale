import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/carenova_logo.dart';


class DoctorDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> doctorData;
  final VoidCallback? onSeeAllRequests;
  const DoctorDashboardScreen({
    super.key,
    required this.doctorData,
    this.onSeeAllRequests,
  });

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _updateAppointmentStatus(String appointmentId, String status) async {
    final finalStatus = status == "declined" ? "cancelled" : status;
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': finalStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Appointment request $finalStatus"),
            backgroundColor: finalStatus == "accepted" ? AppColors.primaryTeal : const Color(0xFFBA1A1A),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error updating appointment status: $e");
    }
  }

  Future<void> _showRescheduleDialog(String appointmentId, String currentDate, String currentTime) async {
    String selectedDate = currentDate;
    String selectedTime = currentTime;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              title: Text(
                "Reschedule Appointment",
                style: GoogleFonts.publicSans(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(LucideIcons.calendar, color: AppColors.primaryTeal),
                    title: Text(selectedDate),
                    trailing: const Icon(Icons.arrow_drop_down),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(LucideIcons.clock, color: AppColors.primaryTeal),
                    title: Text(selectedTime),
                    trailing: const Icon(Icons.arrow_drop_down),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTime = picked.format(context);
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel", style: GoogleFonts.publicSans(color: AppColors.mutedGrayText)),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      await FirebaseFirestore.instance
                          .collection('appointments')
                          .doc(appointmentId)
                          .update({
                        'date': selectedDate,
                        'time': selectedTime,
                        'status': 'accepted', // Auto accept upon reschedule by doctor
                        'updatedAt': FieldValue.serverTimestamp(),
                      });
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Appointment rescheduled and accepted"),
                            backgroundColor: AppColors.primaryTeal,
                          ),
                        );
                      }
                    } catch (e) {
                      debugPrint("Reschedule error: $e");
                    }
                  },
                  child: Text("Reschedule", style: GoogleFonts.publicSans(color: AppColors.primaryTeal, fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outlineSoft, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6.0),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(icon, color: color, size: 20.0),
          ),
          const SizedBox(height: 14.0),
          Text(
            value,
            style: GoogleFonts.publicSans(
              fontSize: 24.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            title,
            style: GoogleFonts.publicSans(
              fontSize: 13.0,
              color: AppColors.secondaryBodyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentRequestCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final patientName = data['patientName'] ?? 'Patient';
    final reason = data['reason'] ?? 'General Consultation';
    final date = data['date'] ?? '';
    final time = data['time'] ?? '';
    final visitType = data['visitType'] ?? 'In clinic';

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outlineSoft, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.0,
                height: 44.0,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4EBF0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.user, color: AppColors.primaryText, size: 20.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: GoogleFonts.publicSans(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    Text(
                      visitType,
                      style: GoogleFonts.publicSans(
                        fontSize: 13.0,
                        color: AppColors.primaryTeal,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24.0, color: AppColors.divider),
          Text(
            "Reason: $reason",
            style: GoogleFonts.publicSans(
              fontSize: 14.0,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              const Icon(LucideIcons.calendar, color: AppColors.mutedGrayText, size: 16.0),
              const SizedBox(width: 6.0),
              Text(
                "$date at $time",
                style: GoogleFonts.publicSans(
                  fontSize: 13.0,
                  color: AppColors.secondaryBodyText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _updateAppointmentStatus(doc.id, "declined"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFBA1A1A),
                    side: const BorderSide(color: Color(0xFFFFD1D1)),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  child: Text(
                    "Decline",
                    style: GoogleFonts.publicSans(fontSize: 14.0, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showRescheduleDialog(doc.id, date, time),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryText,
                    side: const BorderSide(color: AppColors.outline),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  child: Text(
                    "Reschedule",
                    style: GoogleFonts.publicSans(fontSize: 14.0, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _updateAppointmentStatus(doc.id, "accepted"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  child: Text(
                    "Accept",
                    style: GoogleFonts.publicSans(fontSize: 14.0, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorData = widget.doctorData;
    final doctorName = doctorData['name'] ?? 'Doctor';
    final doctorSpecialty = doctorData['specialty'] ?? 'General Doctor';
    final bool availableToday = doctorData['availableToday'] ?? true;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: _currentUid)
          .snapshots(),
      builder: (context, appointmentsSnapshot) {
        int todayCount = 0;
        int pendingCount = 0;
        int completedCount = 0;
        List<DocumentSnapshot> pendingAppointments = [];

        if (appointmentsSnapshot.hasData) {
          final appointments = appointmentsSnapshot.data!.docs;
          
          for (var doc in appointments) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] as String?;
            if (status == 'pending') {
              pendingCount++;
              pendingAppointments.add(doc);
            } else if (status == 'accepted') {
              todayCount++; // Active schedule
            } else if (status == 'completed') {
              completedCount++;
            }
          }
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20.0),
              
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back,",
                          style: GoogleFonts.publicSans(
                            fontSize: 16.0,
                            color: AppColors.secondaryBodyText,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          "Dr. $doctorName",
                          style: AppTextStyles.largeHeading.copyWith(
                            fontSize: 26.0,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          doctorSpecialty,
                          style: GoogleFonts.publicSans(
                            fontSize: 14.0,
                            color: AppColors.primaryTeal,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const CareNovaLogo(
                    size: 56.0,
                    iconSizeOverride: 28.0,
                  ),
                ],
              ),
              const SizedBox(height: 24.0),

              // Availability Toggle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.outlineSoft, width: 1.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.calendarCheck,
                          color: availableToday ? AppColors.primaryTeal : AppColors.mutedGrayText,
                          size: 26.0,
                        ),
                        const SizedBox(width: 14.0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Available Today",
                              style: GoogleFonts.publicSans(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                            ),
                            Text(
                              availableToday ? "Patients can book today" : "Bookings closed for today",
                              style: GoogleFonts.publicSans(
                                fontSize: 13.0,
                                color: AppColors.secondaryBodyText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: availableToday,
                      activeColor: AppColors.primaryTeal,
                      onChanged: (val) async {
                        try {
                          await FirebaseFirestore.instance
                              .collection('doctors')
                              .doc(_currentUid)
                              .update({'availableToday': val});
                        } catch (e) {
                          debugPrint("Error updating availability: $e");
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: "Schedule",
                      value: todayCount.toString(),
                      icon: LucideIcons.calendarRange,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: _buildSummaryCard(
                      title: "Pending",
                      value: pendingCount.toString(),
                      icon: LucideIcons.hourglass,
                      color: const Color(0xFFC084FC), // Muted Purple
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: _buildSummaryCard(
                      title: "Completed",
                      value: completedCount.toString(),
                      icon: LucideIcons.checkCircle,
                      color: const Color(0xFF34D399), // Emerald
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28.0),

              // Pending Requests Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Pending Requests",
                    style: GoogleFonts.publicSans(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onSeeAllRequests,
                    child: Text(
                      "See All",
                      style: GoogleFonts.publicSans(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              if (pendingAppointments.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36.0),
                  alignment: Alignment.center,
                  child: Text(
                    "No pending appointment requests",
                    style: GoogleFonts.publicSans(
                      fontSize: 15.0,
                      color: AppColors.secondaryBodyText,
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingAppointments.length,
                  itemBuilder: (context, index) {
                    return _buildAppointmentRequestCard(pendingAppointments[index]);
                  },
                ),
              const SizedBox(height: 24.0),
            ],
          ),
        );
      },
    );
  }
}
