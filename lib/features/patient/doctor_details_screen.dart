import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DoctorDetailsScreen extends StatefulWidget {
  const DoctorDetailsScreen({super.key});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  String? _selectedSlot;
  bool _isFavorite = false;

  final List<String> _timeSlots = [
    "09:00 AM",
    "10:00 AM",
    "11:30 AM",
    "02:00 PM",
    "03:30 PM",
    "04:30 PM",
  ];

  @override
  Widget build(BuildContext context) {
    // Retrieve doctor data from route arguments
    final doc = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    
    final name = doc['name'] ?? 'Doctor';
    final specialty = doc['specialty'] ?? 'General Doctor';
    final rating = doc['rating'] ?? 4.8;
    final reviews = doc['reviewsCount'] ?? 0;
    final exp = doc['experienceYears'] ?? 5;
    final fee = doc['consultationFee'] ?? 200;
    final bio = doc['bio'] ?? 'Dedicated healthcare professional committing to premium, patient-first clinical services.';
    final clinicName = doc['clinicName'] ?? 'CareNova Health Clinic';
    final address = doc['address'] ?? '15 Boulevard d\'Anfa, Casablanca';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Custom App Bar with Hero Image/Visual Area
          SliverAppBar(
            expandedHeight: 280.0,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: const Icon(LucideIcons.arrowLeft, color: AppColors.primaryText),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? const Color(0xFFBA1A1A) : AppColors.primaryText,
                    ),
                    onPressed: () {
                      setState(() {
                        _isFavorite = !_isFavorite;
                      });
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE5ECE9), Color(0xFFDFE6E8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // A stylized doctor icon or graphic background
                    Positioned(
                      bottom: -20.0,
                      child: Opacity(
                        opacity: 0.15,
                        child: Icon(
                          LucideIcons.user,
                          size: 260.0,
                          color: AppColors.primaryTeal.withOpacity(0.5),
                        ),
                      ),
                    ),
                    // Glassmorphic title container on top of backdrop
                    Container(
                      height: 120.0,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.black.withOpacity(0.4),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Details List
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: AppTextStyles.largeHeading.copyWith(
                                  fontSize: 28.0,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                specialty.toUpperCase(),
                                style: GoogleFonts.publicSans(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryTeal,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20.0),

                    // Quick Stats row
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickStatCard(
                            icon: Icons.star,
                            iconColor: Colors.amber,
                            value: "$rating",
                            label: "$reviews Reviews",
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: _buildQuickStatCard(
                            icon: LucideIcons.briefcase,
                            iconColor: AppColors.primaryTeal,
                            value: "$exp Yrs",
                            label: "Experience",
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: _buildQuickStatCard(
                            icon: LucideIcons.wallet,
                            iconColor: AppColors.primaryTeal,
                            value: "$fee MAD",
                            label: "Consultation",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28.0),

                    // Biography
                    Text(
                      "About Doctor",
                      style: GoogleFonts.publicSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    Text(
                      bio,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.secondaryBodyText,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28.0),

                    // Availability Time Slots
                    Text(
                      "Select Consultation Slot",
                      style: GoogleFonts.publicSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Wrap(
                      spacing: 10.0,
                      runSpacing: 10.0,
                      children: _timeSlots.map((slot) {
                        final isSelected = _selectedSlot == slot;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedSlot = slot;
                            });
                          },
                          borderRadius: BorderRadius.circular(10.0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryTeal : Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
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
                            child: Text(
                              slot,
                              style: GoogleFonts.publicSans(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.primaryText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32.0),

                    // Clinic and Map
                    Text(
                      "Clinic Location",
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
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.outlineSoft),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40.0,
                                height: 40.0,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F4F3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.mapPin,
                                  color: AppColors.primaryTeal,
                                  size: 20.0,
                                ),
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      clinicName,
                                      style: GoogleFonts.publicSans(
                                        fontSize: 15.0,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      address,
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
                          const SizedBox(height: 16.0),
                          
                          // Mock Map Preview with Premium styling (Soft greens/beiges grid)
                          Container(
                            height: 160.0,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF0ED), // Map-like soft green background
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: Stack(
                                children: [
                                  // Grid Map lines
                                  CustomPaint(
                                    size: const Size(double.infinity, 160),
                                    painter: MapGridPainter(),
                                  ),
                                  // Map Route Line
                                  CustomPaint(
                                    size: const Size(double.infinity, 160),
                                    painter: MapRoutePainter(),
                                  ),
                                  // Doctor clinic Marker
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryText,
                                            borderRadius: BorderRadius.circular(6.0),
                                          ),
                                          child: Text(
                                            clinicName,
                                            style: GoogleFonts.publicSans(
                                              color: Colors.white,
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        const Icon(
                                          LucideIcons.mapPin,
                                          color: AppColors.primaryTeal,
                                          size: 28.0,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40.0),
                    
                    // Book Button
                    ElevatedButton(
                      onPressed: () {
                        if (_selectedSlot == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select a time slot first"),
                              backgroundColor: Color(0xFFBA1A1A),
                            ),
                          );
                          return;
                        }
                        Navigator.of(context).pushNamed(
                          '/appointment-booking',
                          arguments: {
                            'doctor': doc,
                            'selectedSlot': _selectedSlot,
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 58.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Book Appointment",
                        style: GoogleFonts.publicSans(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30.0),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.outlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22.0),
          const SizedBox(height: 8.0),
          Text(
            value,
            style: GoogleFonts.publicSans(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            label,
            style: GoogleFonts.publicSans(
              fontSize: 11.0,
              color: AppColors.secondaryBodyText,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom map grid painter to draw nice map routes on custom containers
class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.divider.withOpacity(0.6)
      ..strokeWidth = 1.0;

    // Draw horizontal lines
    for (double i = 0; i < size.height; i += 30.0) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
    // Draw vertical lines
    for (double i = 0; i < size.width; i += 30.0) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MapRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryTeal.withOpacity(0.2)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.7,
        size.width * 0.5,
        size.height * 0.5,
      )
      ..lineTo(size.width * 0.7, size.height * 0.2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
