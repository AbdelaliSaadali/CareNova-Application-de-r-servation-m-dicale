import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AppointmentsScreen extends StatefulWidget {
  final bool isStandalone;
  const AppointmentsScreen({super.key, this.isStandalone = false});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: widget.isStandalone
            ? AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(LucideIcons.arrowLeft, color: AppColors.primaryText),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Appointments",
                  style: GoogleFonts.publicSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                    fontSize: 20.0,
                  ),
                ),
              )
            : null,
        body: SafeArea(
          top: !widget.isStandalone,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.isStandalone) ...[
                  const SizedBox(height: 20.0),
                  Text(
                    "Appointments",
                    style: AppTextStyles.largeHeading.copyWith(fontSize: 28.0),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    "Manage your upcoming visits and history",
                    style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
                  ),
                ],
                const SizedBox(height: 16.0),
                TabBar(
                  labelColor: AppColors.primaryTeal,
                  unselectedLabelColor: AppColors.mutedGrayText,
                  indicatorColor: AppColors.primaryTeal,
                  labelStyle: GoogleFonts.publicSans(fontWeight: FontWeight.w600, fontSize: 14.0),
                  tabs: const [
                    Tab(text: "Upcoming"),
                    Tab(text: "Completed"),
                    Tab(text: "Cancelled"),
                  ],
                ),
                const SizedBox(height: 16.0),
                Expanded(
                  child: TabBarView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildAppointmentsList("upcoming"),
                      _buildAppointmentsList("completed"),
                      _buildAppointmentsList("cancelled"),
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

  Widget _buildAppointmentsList(String filterType) {
    Query query = FirebaseFirestore.instance
        .collection('appointments')
        .where('patientId', isEqualTo: _currentUid);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "No $filterType appointments found.",
              style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        
        // Filter programmatically due to composite index limits in first runs
        final filtered = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = (data['status'] as String? ?? 'pending').toLowerCase();
          
          if (filterType == "upcoming") {
            return status == "pending" || status == "accepted";
          } else if (filterType == "completed") {
            return status == "completed";
          } else {
            // Cancelled or declined
            return status == "cancelled" || status == "declined";
          }
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              "No $filterType appointments found.",
              style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
            ),
          );
        }

        // Sort by updatedAt descending or date
        filtered.sort((a, b) {
          final aDate = (a.data() as Map<String, dynamic>)['date'] as String? ?? '';
          final bDate = (b.data() as Map<String, dynamic>)['date'] as String? ?? '';
          return bDate.compareTo(aDate); // Latest first
        });

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            return _buildAppointmentCard(filtered[index]);
          },
        );
      },
    );
  }

  Widget _buildAppointmentCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final appointmentId = doc.id;
    final doctorName = data['doctorName'] ?? 'Doctor';
    final specialty = data['specialty'] ?? 'General Doctor';
    final date = data['date'] ?? '';
    final time = data['time'] ?? '';
    final visitType = data['visitType'] ?? 'In clinic';
    final status = (data['status'] as String? ?? 'pending').toLowerCase();
    
    final bool isUpcoming = status == "pending" || status == "accepted";

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outlineSoft, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusChip(status),
              Text(
                visitType,
                style: GoogleFonts.publicSans(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedGrayText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Text(
            doctorName,
            style: GoogleFonts.publicSans(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            specialty,
            style: GoogleFonts.publicSans(
              fontSize: 14.0,
              color: AppColors.secondaryBodyText,
            ),
          ),
          if (data['reason'] != null && (data['reason'] as String).isNotEmpty) ...[
            const SizedBox(height: 8.0),
            Text(
              "Reason: ${data['reason']}",
              style: GoogleFonts.publicSans(
                fontSize: 13.0,
                color: AppColors.mutedGrayText,
              ),
            ),
          ],
          const SizedBox(height: 16.0),
          const Divider(color: AppColors.divider, height: 1.0),
          const SizedBox(height: 16.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.calendar, color: AppColors.primaryTeal, size: 16.0),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      "$date at $time",
                      style: GoogleFonts.publicSans(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (isUpcoming) ...[
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => _showRescheduleDialog(appointmentId, date, time),
                      child: Text(
                        "Reschedule",
                        style: GoogleFonts.publicSans(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    GestureDetector(
                      onTap: () => _confirmCancelAppointment(appointmentId),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.publicSans(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFBA1A1A),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color text;
    switch (status.toLowerCase()) {
      case 'accepted':
        bg = const Color(0xFFE9F3F2);
        text = AppColors.primaryTeal;
        break;
      case 'completed':
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF047857);
        break;
      case 'pending':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFB45309);
        break;
      default: // cancelled / declined
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFFB91C1C);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.publicSans(
          fontSize: 11.0,
          fontWeight: FontWeight.w600,
          color: text,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Future<void> _confirmCancelAppointment(String appointmentId) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: Text(
            "Cancel Appointment",
            style: GoogleFonts.publicSans(fontWeight: FontWeight.w600, color: AppColors.primaryText),
          ),
          content: Text(
            "Are you sure you want to cancel this appointment request? This action cannot be undone.",
            style: GoogleFonts.publicSans(color: AppColors.secondaryBodyText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("No, Keep", style: GoogleFonts.publicSans(color: AppColors.mutedGrayText)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text("Yes, Cancel", style: GoogleFonts.publicSans(color: const Color(0xFFBA1A1A), fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(appointmentId)
            .update({
          'status': 'cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Appointment cancelled successfully"), backgroundColor: Color(0xFFBA1A1A)),
          );
        }
      } catch (e) {
        debugPrint("Error cancelling appointment: $e");
      }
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
                        'status': 'pending', // Revert to pending for doctor review
                        'updatedAt': FieldValue.serverTimestamp(),
                      });
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Appointment rescheduled. Awaiting doctor confirmation."),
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
}
