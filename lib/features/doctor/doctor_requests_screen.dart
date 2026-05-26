import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DoctorRequestsScreen extends StatefulWidget {
  const DoctorRequestsScreen({super.key});

  @override
  State<DoctorRequestsScreen> createState() => _DoctorRequestsScreenState();
}

class _DoctorRequestsScreenState extends State<DoctorRequestsScreen> {
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _updateAppointmentStatus(String appointmentId, String status) async {
    // Map "declined" to "cancelled" as per Task 2 requirements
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
            backgroundColor: finalStatus == "accepted" || finalStatus == "completed" 
                ? AppColors.primaryTeal 
                : const Color(0xFFBA1A1A),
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

  Widget _buildRequestsList(String targetStatus) {
    Query query = FirebaseFirestore.instance
        .collection('appointments')
        .where('doctorId', isEqualTo: _currentUid);
        
    if (targetStatus == "cancelled") {
      // Show both declined and cancelled
      return StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal)));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading requests",
                style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
              ),
            );
          }
          final allDocs = snapshot.data?.docs ?? [];
          final filtered = allDocs.where((doc) {
            final status = (doc.data() as Map<String, dynamic>)['status'] as String?;
            return status == "declined" || status == "cancelled";
          }).toList();

          return _buildAppointmentGrid(filtered, targetStatus);
        },
      );
    } else {
      query = query.where('status', isEqualTo: targetStatus);
      return StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal)));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading requests",
                style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
              ),
            );
          }
          return _buildAppointmentGrid(snapshot.data?.docs ?? [], targetStatus);
        },
      );
    }
  }

  Widget _buildAppointmentGrid(List<DocumentSnapshot> docs, String tabStatus) {
    if (docs.isEmpty) {
      return Center(
        child: Text(
          "No $tabStatus requests found.",
          style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        final patientName = data['patientName'] ?? 'Patient';
        final reason = data['reason'] ?? 'General Consultation';
        final notes = data['notes'] ?? '';
        final date = data['date'] ?? '';
        final time = data['time'] ?? '';
        final visitType = data['visitType'] ?? 'In clinic';
        final status = data['status'] ?? 'pending';

        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: AppColors.outlineSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    patientName,
                    style: GoogleFonts.publicSans(fontSize: 16.0, fontWeight: FontWeight.w600, color: AppColors.primaryText),
                  ),
                  _buildStatusChip(status),
                ],
              ),
              const SizedBox(height: 8.0),
              Text(
                "Reason: $reason",
                style: GoogleFonts.publicSans(fontSize: 14.0, color: AppColors.secondaryBodyText, fontWeight: FontWeight.w500),
              ),
              if (notes.toString().trim().isNotEmpty) ...[
                const SizedBox(height: 4.0),
                Text(
                  "Notes: $notes",
                  style: GoogleFonts.publicSans(fontSize: 13.0, color: AppColors.mutedGrayText, fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 6.0),
              Text(
                "$date at $time | $visitType",
                style: GoogleFonts.publicSans(fontSize: 13.0, color: AppColors.mutedGrayText, fontWeight: FontWeight.w500),
              ),
              
              if (status == "accepted") ...[
                const SizedBox(height: 12.0),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showRescheduleDialog(doc.id, date, time),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryText,
                          side: const BorderSide(color: AppColors.outline),
                        ),
                        child: const Text("Reschedule"),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _updateAppointmentStatus(doc.id, "completed"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTeal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: const Text("Mark Completed"),
                      ),
                    ),
                  ],
                ),
              ] else if (status == "pending") ...[
                const SizedBox(height: 12.0),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _updateAppointmentStatus(doc.id, "declined"),
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFBA1A1A)),
                        child: const Text("Decline"),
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
                        ),
                        child: const Text("Accept"),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showRescheduleDialog(doc.id, date, time),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryText,
                          side: const BorderSide(color: AppColors.outline),
                        ),
                        child: const Text("Reschedule"),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color text;
    switch (status.toLowerCase()) {
      case 'accepted':
        bg = const Color(0xFFE0F2FE);
        text = const Color(0xFF0369A1);
        break;
      case 'completed':
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF047857);
        break;
      case 'pending':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFB45309);
        break;
      default:
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFFB91C1C);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.publicSans(fontSize: 10.0, fontWeight: FontWeight.w700, color: text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20.0),
                Text(
                  "Appointment Requests",
                  style: AppTextStyles.largeHeading.copyWith(fontSize: 26.0),
                ),
                Text(
                  "Review and manage patient bookings",
                  style: GoogleFonts.publicSans(fontSize: 14.0, color: AppColors.secondaryBodyText),
                ),
                const SizedBox(height: 12.0),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primaryTeal,
                  unselectedLabelColor: AppColors.mutedGrayText,
                  indicatorColor: AppColors.primaryTeal,
                  labelStyle: GoogleFonts.publicSans(fontWeight: FontWeight.w600, fontSize: 14.0),
                  tabs: const [
                    Tab(text: "Pending"),
                    Tab(text: "Accepted"),
                    Tab(text: "Completed"),
                    Tab(text: "Cancelled"),
                  ],
                ),
                const SizedBox(height: 16.0),
                Expanded(
                  child: TabBarView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildRequestsList("pending"),
                      _buildRequestsList("accepted"),
                      _buildRequestsList("completed"),
                      _buildRequestsList("cancelled"), // handles both cancelled & declined
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
