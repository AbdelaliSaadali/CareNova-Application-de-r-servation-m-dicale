import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/firestore_error_helper.dart';

class DoctorProfileScreen extends StatefulWidget {
  final Map<String, dynamic> doctorData;
  const DoctorProfileScreen({super.key, required this.doctorData});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  
  // Profile editing controllers
  final TextEditingController _specialtyController = TextEditingController();
  final TextEditingController _clinicNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _feeController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  bool _isProfileEditing = false;
  bool _isLoadingProfileUpdate = false;

  @override
  void dispose() {
    _specialtyController.dispose();
    _clinicNameController.dispose();
    _locationController.dispose();
    _feeController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleSignOut() async {
    try {
      await AuthService.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/auth-gate', (route) => false);
      }
    } catch (e) {
      debugPrint("Sign out error: $e");
    }
  }

  Future<void> _saveDoctorProfileSettings() async {
    final spec = _specialtyController.text.trim();
    final clinic = _clinicNameController.text.trim();
    final loc = _locationController.text.trim();
    final feeStr = _feeController.text.trim();
    final bio = _bioController.text.trim();
    
    if (spec.isEmpty || clinic.isEmpty || loc.isEmpty || feeStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields except Bio are required"), backgroundColor: Color(0xFFBA1A1A)),
      );
      return;
    }
    
    final int? fee = int.tryParse(feeStr);
    if (fee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Consultation fee must be a valid number"), backgroundColor: Color(0xFFBA1A1A)),
      );
      return;
    }

    setState(() {
      _isLoadingProfileUpdate = true;
    });

    try {
      // Update Firestore docs
      await FirebaseFirestore.instance.collection('doctors').doc(_currentUid).update({
        'specialty': spec,
        'clinicName': clinic,
        'address': loc,
        'consultationFee': fee,
        'bio': bio,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      await FirebaseFirestore.instance.collection('users').doc(_currentUid).update({
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _isProfileEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Workspace settings updated successfully"), backgroundColor: AppColors.primaryTeal),
        );
      }
    } catch (e) {
      debugPrint("Update settings error: $e");
      if (mounted) {
        final friendlyMsg = FirestoreErrorHelper.getFriendlyErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Update failed: $friendlyMsg"), backgroundColor: const Color(0xFFBA1A1A)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProfileUpdate = false;
        });
      }
    }
  }

  Widget _buildProfileInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.mutedGrayText, size: 20.0),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.publicSans(fontSize: 12.0, color: AppColors.mutedGrayText, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2.0),
              Text(
                value,
                style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.primaryText, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.publicSans(
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.mutedGrayText,
          ),
        ),
        const SizedBox(height: 8.0),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: AppColors.outlineSoft, width: 1.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.primaryText),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.mutedGrayText),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final docData = widget.doctorData;

    if (!_isProfileEditing) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20.0),
            Text(
              "Doctor Profile",
              style: AppTextStyles.largeHeading.copyWith(fontSize: 26.0),
            ),
            const SizedBox(height: 24.0),
            
            // Info Card
            GlassCard(
              padding: const EdgeInsets.all(24.0),
              borderRadius: 16.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30.0,
                        backgroundColor: AppColors.primaryTeal.withOpacity(0.1),
                        child: const Icon(LucideIcons.user, color: AppColors.primaryTeal, size: 30.0),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Dr. ${docData['name'] ?? ''}",
                              style: GoogleFonts.publicSans(fontSize: 18.0, fontWeight: FontWeight.w600, color: AppColors.primaryText),
                            ),
                            Text(
                              docData['specialty'] ?? 'General Doctor',
                              style: GoogleFonts.publicSans(fontSize: 14.0, color: AppColors.secondaryBodyText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32.0, color: AppColors.divider),
                  
                  _buildProfileInfoRow(LucideIcons.building, "Clinic", docData['clinicName'] ?? 'CareNova Clinic'),
                  const SizedBox(height: 14.0),
                  _buildProfileInfoRow(LucideIcons.mapPin, "Location", docData['address'] ?? 'Casablanca, Morocco'),
                  const SizedBox(height: 14.0),
                  _buildProfileInfoRow(LucideIcons.dollarSign, "Consultation Fee", "${docData['consultationFee'] ?? 200} MAD"),
                  const SizedBox(height: 14.0),
                  _buildProfileInfoRow(LucideIcons.fileText, "Bio", docData['bio'] ?? 'No bio provided.'),
                ],
              ),
            ),
            const SizedBox(height: 28.0),
            
            PrimaryButton(
              text: "Edit Workspace Settings",
              height: 56.0,
              borderRadius: 10.0,
              onPressed: () {
                setState(() {
                  _specialtyController.text = docData['specialty'] ?? '';
                  _clinicNameController.text = docData['clinicName'] ?? '';
                  _locationController.text = docData['address'] ?? '';
                  _feeController.text = (docData['consultationFee'] ?? 200).toString();
                  _bioController.text = docData['bio'] ?? '';
                  _isProfileEditing = true;
                });
              },
            ),
            const SizedBox(height: 16.0),
            
            SizedBox(
              width: double.infinity,
              height: 56.0,
              child: OutlinedButton(
                onPressed: _handleSignOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFBA1A1A),
                  side: const BorderSide(color: Color(0xFFFFD1D1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                ),
                child: Text(
                  "Sign Out",
                  style: GoogleFonts.publicSans(fontSize: 16.0, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Editing view
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20.0),
            Row(
              children: [
                IconButton(
                  icon: const Icon(LucideIcons.arrowLeft, color: AppColors.primaryText),
                  onPressed: () => setState(() => _isProfileEditing = false),
                ),
                const SizedBox(width: 8.0),
                Text(
                  "Edit Workspace",
                  style: AppTextStyles.largeHeading.copyWith(fontSize: 24.0),
                ),
              ],
            ),
            const SizedBox(height: 24.0),
            
            _buildInputField("Specialty", _specialtyController, "e.g. Cardiology, Neurology"),
            const SizedBox(height: 16.0),
            _buildInputField("Clinic Name", _clinicNameController, "e.g. CareNova Specialty Center"),
            const SizedBox(height: 16.0),
            _buildInputField("Address", _locationController, "e.g. 15 Bd Anfa, Casablanca"),
            const SizedBox(height: 16.0),
            _buildInputField("Consultation Fee (MAD)", _feeController, "e.g. 250", keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            _buildInputField("Biography / About", _bioController, "Details about your medical background...", maxLines: 4),
            const SizedBox(height: 28.0),
            
            _isLoadingProfileUpdate
                ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal)))
                : PrimaryButton(
                    text: "Save Settings",
                    height: 56.0,
                    borderRadius: 10.0,
                    onPressed: _saveDoctorProfileSettings,
                  ),
            const SizedBox(height: 36.0),
          ],
        ),
      );
    }
  }
}
