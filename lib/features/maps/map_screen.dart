import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';

class MapScreen extends StatefulWidget {
  final bool isStandalone;
  const MapScreen({super.key, this.isStandalone = false});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _searchQuery = "";
  Map<String, dynamic>? _selectedClinic;
  bool _showingDirections = false;
  String _directionsClinicName = "";

  final List<Map<String, dynamic>> _clinics = [
    {
      "name": "CareNova Casablanca Hub",
      "address": "15 Boulevard d'Anfa, Casablanca",
      "distance": "0.8 km",
      "doctorsCount": 3,
      "rating": 4.9,
      "lat": 33.5898,
      "lng": -7.6038,
      "phone": "+212 522-123456",
      "doctors": ["Dr. Catherine Hayes (Cardiology)", "Dr. Marcus Vance (Neurology)"]
    },
    {
      "name": "Anfa Medical Gardens",
      "address": "120 Boulevard Zerktouni, Casablanca",
      "distance": "1.7 km",
      "doctorsCount": 2,
      "rating": 4.7,
      "lat": 33.5731,
      "lng": -7.5898,
      "phone": "+212 522-654321",
      "doctors": ["Dr. Sarah Jenkins (Pediatrics)", "Dr. Alan Mercer (Dentistry)"]
    },
    {
      "name": "Maârif Health Center",
      "address": "45 Rue Jean Jaurès, Casablanca",
      "distance": "3.2 km",
      "doctorsCount": 1,
      "rating": 4.6,
      "lat": 33.5684,
      "lng": -7.6322,
      "phone": "+212 522-987654",
      "doctors": ["Dr. Elena Rostova (Dermatology)"]
    }
  ];

  @override
  void initState() {
    super.initState();
    _selectedClinic = _clinics[0]; // Default selection
  }

  Future<void> _launchMapsUrl(Map<String, dynamic> clinic) async {
    final lat = clinic['lat'] as double;
    final lng = clinic['lng'] as double;
    final name = Uri.encodeComponent(clinic['name'] as String);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng&query_place_id=$name',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback: open maps with just coordinates
      final fallback = Uri.parse('https://maps.google.com/?q=$lat,$lng');
      if (await canLaunchUrl(fallback)) {
        await launchUrl(fallback, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredClinics = _clinics.where((c) {
      return c['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c['address'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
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
                "Clinic Map Locator",
                style: GoogleFonts.publicSans(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                  fontSize: 20.0,
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          // 1. Premium Custom Mock Map Canvas & Pins inside InteractiveViewer
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 2.5,
              boundaryMargin: const EdgeInsets.all(200.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: Stack(
                  children: [
                    // Map Background Canvas
                    Positioned.fill(
                      child: Container(
                        color: const Color(0xFFF4F3EF), // Soft map beige
                        child: CustomPaint(
                          painter: _CasablancaMapPainter(
                            clinics: _clinics,
                            selectedClinic: _selectedClinic,
                          ),
                        ),
                      ),
                    ),

                    // Map Pins Overlay
                    ..._clinics.map((clinic) {
                      final isSelected = _selectedClinic?['name'] == clinic['name'];
                      return _buildMapPin(clinic, isSelected);
                    }),
                  ],
                ),
              ),
            ),
          ),

          // 3. Search Overlay
          Positioned(
            top: 20.0,
            left: 20.0,
            right: 20.0,
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    height: 56.0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: AppColors.outlineSoft, width: 1.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12.0,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, color: AppColors.mutedGrayText, size: 22.0),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: TextField(
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: GoogleFonts.publicSans(fontSize: 16.0, color: AppColors.primaryText),
                            decoration: InputDecoration(
                              hintText: "Search Casablanca clinics...",
                              hintStyle: GoogleFonts.publicSans(fontSize: 16.0, color: AppColors.mutedGrayText),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const Icon(LucideIcons.sliders, color: AppColors.primaryTeal, size: 20.0),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Directions Modal Overlay
          if (_showingDirections)
            Positioned(
              top: 100.0,
              left: 20.0,
              right: 20.0,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.primaryText, // Dark navy
                  borderRadius: BorderRadius.circular(12.0),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 16.0, offset: const Offset(0, 8)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(LucideIcons.navigation, color: AppColors.primaryTeal, size: 20.0),
                            const SizedBox(width: 8.0),
                            Text(
                              "DIRECTIONS ENABLED",
                              style: GoogleFonts.publicSans(fontSize: 12.0, color: AppColors.primaryTeal, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.x, color: Colors.white, size: 18.0),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() => _showingDirections = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "Routing to $_directionsClinicName",
                      style: GoogleFonts.publicSans(fontSize: 16.0, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      "Distance: ${_selectedClinic?['distance'] ?? '1.2 km'} • Travel time: 7 mins (Light Traffic)",
                      style: GoogleFonts.publicSans(fontSize: 13.0, color: AppColors.outlineSoft),
                    ),
                  ],
                ),
              ),
            ),

          // 5. Bottom Clinic Details Slider
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomClinicSlider(filteredClinics),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPin(Map<String, dynamic> clinic, bool isSelected) {
    // Normalization logic to map coordinates dynamically
    // Moroccan coords: lat 33.5731, lng -7.5898
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    if (screenWidth == 0 || screenHeight == 0) return const SizedBox.shrink();

    // Casablanca center offset coordinates mapped to screen width/height fractions
    double x = screenWidth * 0.5;
    double y = screenHeight * 0.45;

    if (clinic['name'].toString().contains("Casablanca Hub")) {
      x = screenWidth * 0.35;
      y = screenHeight * 0.38;
    } else if (clinic['name'].toString().contains("Anfa Medical")) {
      x = screenWidth * 0.62;
      y = screenHeight * 0.48;
    } else {
      x = screenWidth * 0.28;
      y = screenHeight * 0.58;
    }

    return Positioned(
      left: x - 20,
      top: y - 40,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedClinic = clinic;
            _showingDirections = false;
          });
        },
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTeal : Colors.white,
                borderRadius: BorderRadius.circular(20.0),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                ],
                border: Border.all(color: AppColors.outlineSoft, width: 1.0),
              ),
              child: Text(
                clinic['distance'],
                style: GoogleFonts.publicSans(
                  fontSize: 11.0,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.primaryText,
                ),
              ),
            ),
            Icon(
              LucideIcons.mapPin,
              color: isSelected ? AppColors.primaryTeal : const Color(0xFFBA1A1A),
              size: isSelected ? 36.0 : 28.0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomClinicSlider(List<Map<String, dynamic>> filteredClinics) {
    if (_selectedClinic == null) return const SizedBox.shrink();
    final clinic = _selectedClinic!;
    
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20.0,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 50.0,
              height: 5.0,
              decoration: BoxDecoration(
                color: AppColors.outlineSoft,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
          const SizedBox(height: 16.0),

          // Clinic details header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinic['name'],
                      style: GoogleFonts.publicSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      clinic['address'],
                      style: GoogleFonts.publicSans(
                        fontSize: 13.0,
                        color: AppColors.secondaryBodyText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F3F2),
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14.0),
                    const SizedBox(width: 4.0),
                    Text(
                      "${clinic['rating']}",
                      style: GoogleFonts.publicSans(
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Available Doctors sub-header
          Text(
            "AVAILABLE DOCTORS (${clinic['doctorsCount']})",
            style: GoogleFonts.publicSans(
              fontSize: 11.0,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedGrayText,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8.0),
          
          Column(
            children: (clinic['doctors'] as List<String>).map((docStr) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  children: [
                    const Icon(LucideIcons.userCheck, color: AppColors.primaryTeal, size: 16.0),
                    const SizedBox(width: 8.0),
                    Text(
                      docStr,
                      style: GoogleFonts.publicSans(
                        fontSize: 13.0,
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18.0),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    setState(() {
                      _showingDirections = true;
                      _directionsClinicName = clinic['name'];
                    });
                    await _launchMapsUrl(clinic);
                  },
                  icon: const Icon(LucideIcons.navigation, size: 16.0),
                  label: const Text("Get Directions"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryText,
                    side: const BorderSide(color: AppColors.outline),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to doctors list to book one of the available doctors
                    Navigator.of(context).pushNamed('/patient-doctors');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "Book Clinic Doctor",
                    style: GoogleFonts.publicSans(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Casablanca Map Custom Painter (renders roads/parks mock visual)
class _CasablancaMapPainter extends CustomPainter {
  final List<Map<String, dynamic>> clinics;
  final Map<String, dynamic>? selectedClinic;

  _CasablancaMapPainter({required this.clinics, this.selectedClinic});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round;

    final Paint borderPaint = Paint()
      ..color = const Color(0xFFE2DFD9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16.0
      ..strokeCap = StrokeCap.round;

    final Paint parkPaint = Paint()
      ..color = const Color(0xFFE1ECE6)
      ..style = PaintingStyle.fill;

    // Draw a park/greenery area
    canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * 0.2, 100, 100), parkPaint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.6), 60.0, parkPaint);

    // Draw main boulevard layout lines
    final List<Path> roadPaths = [];

    // Boulevard d'Anfa mock road path
    final path1 = Path();
    path1.moveTo(0, size.height * 0.3);
    path1.quadraticBezierTo(size.width * 0.5, size.height * 0.45, size.width, size.height * 0.4);
    roadPaths.add(path1);

    // Boulevard Zerktouni mock road path
    final path2 = Path();
    path2.moveTo(size.width * 0.2, 0);
    path2.lineTo(size.width * 0.7, size.height);
    roadPaths.add(path2);

    // Draw borders first, then inner roads
    for (var path in roadPaths) {
      canvas.drawPath(path, borderPaint);
    }
    for (var path in roadPaths) {
      canvas.drawPath(path, roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
