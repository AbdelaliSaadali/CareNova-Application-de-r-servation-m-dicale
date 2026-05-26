import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/firestore_error_helper.dart';

class AppointmentBookingScreen extends StatefulWidget {
  const AppointmentBookingScreen({super.key});

  @override
  State<AppointmentBookingScreen> createState() => _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  late DateTime _selectedDate;
  late String _selectedTime;
  String _visitType = "In Clinic";
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isLoading = false;

  final List<DateTime> _nextDays = List.generate(7, (index) => DateTime.now().add(Duration(days: index)));

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _selectedTime = args['selectedSlot'] ?? '09:00 AM';
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitBooking(Map<String, dynamic> doctor) async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please state the reason for your visit"),
          backgroundColor: Color(0xFFBA1A1A),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User is not signed in.");

      // Fetch user profile info to get the patient's actual name
      final userSnap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final patientName = userSnap.data()?['name'] ?? user.displayName ?? 'Patient';

      final dateString = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

      final apptRef = FirebaseFirestore.instance.collection('appointments').doc();
      final Map<String, dynamic> apptData = {
        'id': apptRef.id,
        'patientId': user.uid,
        'patientName': patientName,
        'doctorId': doctor['uid'] ?? doctor['id'] ?? '',
        'doctorName': doctor['name'] ?? 'Doctor',
        'specialty': doctor['specialty'] ?? 'General Doctor',
        'clinicName': doctor['clinicName'] ?? 'CareNova Health Clinic',
        'location': doctor['address'] ?? 'Casablanca, Morocco',
        'address': doctor['address'] ?? 'Casablanca, Morocco',
        'date': dateString,
        'time': _selectedTime,
        'visitType': _visitType,
        'reason': _reasonController.text.trim(),
        'notes': _notesController.text.trim(),
        'status': 'pending',
        'reminderEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await apptRef.set(apptData);

      // Create a local notification log / trigger here if needed
      try {
        await FirebaseFirestore.instance.collection('notifications').add({
          'userId': user.uid,
          'title': 'Appointment Requested',
          'body': 'Your appointment with ${doctor['name']} has been requested for $dateString at $_selectedTime.',
          'type': 'booking_request',
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (notifErr) {
        debugPrint("Failed to write booking notification: $notifErr");
      }

      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          '/booking-confirmation',
          arguments: apptData,
        );
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = FirestoreErrorHelper.getFriendlyErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Booking failed: $friendlyMsg"),
            backgroundColor: const Color(0xFFBA1A1A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final doctor = args['doctor'] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Confirm Booking",
          style: GoogleFonts.publicSans(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
            fontSize: 20.0,
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor Summary Card
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: AppColors.outlineSoft),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48.0,
                        height: 48.0,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE5ECE9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          LucideIcons.user,
                          color: AppColors.primaryTeal,
                          size: 22.0,
                        ),
                      ),
                      const SizedBox(width: 14.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doctor['name'] ?? 'Doctor',
                              style: GoogleFonts.publicSans(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              "${doctor['specialty'] ?? 'General'} • ${doctor['clinicName'] ?? 'CareNova Clinic'}",
                              style: GoogleFonts.publicSans(
                                fontSize: 13.0,
                                color: AppColors.secondaryBodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28.0),

                // Select Date (Horizontal Scroll)
                Text(
                  "Select Date",
                  style: GoogleFonts.publicSans(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12.0),
                SizedBox(
                  height: 90.0,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _nextDays.length,
                    itemBuilder: (context, index) {
                      final day = _nextDays[index];
                      final isSelected = day.year == _selectedDate.year &&
                          day.month == _selectedDate.month &&
                          day.day == _selectedDate.day;

                      final dayName = _getDayName(day.weekday);
                      final dayNum = day.day.toString();

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDate = day;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 65.0,
                          margin: const EdgeInsets.only(right: 12.0),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryTeal : Colors.white,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryTeal : AppColors.outlineSoft,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dayName,
                                style: GoogleFonts.publicSans(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected ? Colors.white.withOpacity(0.8) : AppColors.secondaryBodyText,
                                ),
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                dayNum,
                                style: GoogleFonts.publicSans(
                                  fontSize: 20.0,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28.0),

                // Selected Time Info
                Text(
                  "Selected Time Slot",
                  style: GoogleFonts.publicSans(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12.0),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: AppColors.outlineSoft),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.clock, color: AppColors.primaryTeal),
                      const SizedBox(width: 12.0),
                      Text(
                        _selectedTime,
                        style: GoogleFonts.publicSans(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "Selected in details",
                        style: GoogleFonts.publicSans(
                          fontSize: 12.0,
                          color: AppColors.mutedGrayText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28.0),

                // Visit Type Selection
                Text(
                  "Consultation Type",
                  style: GoogleFonts.publicSans(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  children: [
                    Expanded(
                      child: _buildVisitTypeCard(
                        title: "In Clinic",
                        subtitle: "Face-to-face visit",
                        icon: LucideIcons.building,
                        isSelected: _visitType == "In Clinic",
                        onTap: () => setState(() => _visitType = "In Clinic"),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: _buildVisitTypeCard(
                        title: "Online Video",
                        subtitle: "Consult from home",
                        icon: LucideIcons.video,
                        isSelected: _visitType == "Online Video",
                        onTap: () => setState(() => _visitType = "Online Video"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28.0),

                // Reason for Visit
                Text(
                  "Reason for Visit",
                  style: GoogleFonts.publicSans(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12.0),
                TextFormField(
                  controller: _reasonController,
                  maxLines: 2,
                  style: GoogleFonts.publicSans(color: AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: "e.g., Annual checkup, chest discomfort, checkup on medications...",
                    hintStyle: GoogleFonts.publicSans(color: AppColors.outlineSoft),
                    fillColor: Colors.white,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: AppColors.outlineSoft),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                // Notes/Symptom descriptions
                Text(
                  "Additional Notes (Optional)",
                  style: GoogleFonts.publicSans(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12.0),
                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  style: GoogleFonts.publicSans(color: AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: "Describe any symptoms, current medications or additional info...",
                    hintStyle: GoogleFonts.publicSans(color: AppColors.outlineSoft),
                    fillColor: Colors.white,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: AppColors.outlineSoft),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 40.0),

                // Submit Button
                ElevatedButton(
                  onPressed: _isLoading ? null : () => _submitBooking(doctor),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 58.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white))
                      : Text(
                          "Request Appointment",
                          style: GoogleFonts.publicSans(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
                const SizedBox(height: 40.0),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black12,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVisitTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTeal : Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.outlineSoft,
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 4.0,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.primaryTeal,
              size: 24.0,
            ),
            const SizedBox(height: 14.0),
            Text(
              title,
              style: GoogleFonts.publicSans(
                fontSize: 15.0,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              subtitle,
              style: GoogleFonts.publicSans(
                fontSize: 11.0,
                color: isSelected ? Colors.white.withOpacity(0.8) : AppColors.secondaryBodyText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return "Mon";
      case 2:
        return "Tue";
      case 3:
        return "Wed";
      case 4:
        return "Thu";
      case 5:
        return "Fri";
      case 6:
        return "Sat";
      case 7:
        return "Sun";
      default:
        return "";
    }
  }
}
