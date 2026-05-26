import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DoctorsScreen extends StatefulWidget {
  final bool isStandalone;
  const DoctorsScreen({super.key, this.isStandalone = false});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  String _searchQuery = "";
  String _selectedSpecialty = "All";
  bool _filterAvailableToday = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _specialties = [
    {"name": "All", "icon": LucideIcons.grid},
    {"name": "General Doctor", "icon": LucideIcons.userCheck},
    {"name": "Cardiology", "icon": LucideIcons.heart},
    {"name": "Dentistry", "icon": LucideIcons.smile},
    {"name": "Pediatrics", "icon": LucideIcons.baby},
    {"name": "Neurology", "icon": LucideIcons.activity},
    {"name": "Dermatology", "icon": LucideIcons.sparkles},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Static fallback doctors if Firestore is empty
  final List<Map<String, dynamic>> _staticDoctors = [
    {
      "uid": "static1",
      "name": "Dr. Catherine Hayes",
      "specialty": "Cardiology",
      "rating": 4.9,
      "reviewsCount": 124,
      "experienceYears": 8,
      "clinicName": "CareNova Heart Center",
      "address": "Casablanca, Morocco",
      "consultationFee": 250,
      "availableToday": true,
      "nextAvailableSlot": "Today, 16:00",
      "bio": "Experienced cardiologist specializing in preventative care and heart health.",
    },
    {
      "uid": "static2",
      "name": "Dr. Marcus Vance",
      "specialty": "Neurology",
      "rating": 4.8,
      "reviewsCount": 98,
      "experienceYears": 10,
      "clinicName": "CareNova Neuro Hub",
      "address": "Casablanca, Morocco",
      "consultationFee": 300,
      "availableToday": false,
      "nextAvailableSlot": "Tomorrow, 10:30",
      "bio": "Board-certified neurologist focusing on migraine therapies and neuromuscular disorders.",
    },
    {
      "uid": "static3",
      "name": "Dr. Sarah Jenkins",
      "specialty": "Pediatrics",
      "rating": 5.0,
      "reviewsCount": 210,
      "experienceYears": 6,
      "clinicName": "Teal Pediatrics Clinic",
      "address": "Casablanca, Morocco",
      "consultationFee": 200,
      "availableToday": true,
      "nextAvailableSlot": "Today, 17:30",
      "bio": "Compassionate pediatrician dedicated to comprehensive developmental healthcare for children.",
    },
  ];

  @override
  Widget build(BuildContext context) {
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
                "Find Doctors",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.isStandalone) ...[
              Padding(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 20.0),
                child: Text(
                  "Find Doctors",
                  style: AppTextStyles.largeHeading.copyWith(fontSize: 28.0),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
                child: Text(
                  "Search and book specialist consults instantly",
                  style: GoogleFonts.publicSans(fontSize: 14.0, color: AppColors.secondaryBodyText),
                ),
              ),
            ],
            
            // Search Bar & Filter Today
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Container(
                    height: 56.0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: AppColors.outlineSoft, width: 1.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, color: AppColors.mutedGrayText, size: 22.0),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: GoogleFonts.publicSans(fontSize: 16.0, color: AppColors.primaryText),
                            decoration: InputDecoration(
                              hintText: "Search name, specialty...",
                              hintStyle: GoogleFonts.publicSans(fontSize: 16.0, color: AppColors.mutedGrayText),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = "";
                              });
                            },
                            child: const Icon(LucideIcons.x, color: AppColors.mutedGrayText, size: 18.0),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  
                  // Filter Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.calendarCheck,
                            size: 18.0,
                            color: _filterAvailableToday ? AppColors.primaryTeal : AppColors.mutedGrayText,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            "Show Available Today Only",
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: _filterAvailableToday ? AppColors.primaryTeal : AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _filterAvailableToday,
                        activeColor: AppColors.primaryTeal,
                        onChanged: (val) => setState(() => _filterAvailableToday = val),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Specialty Chips List
            SizedBox(
              height: 44.0,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                itemCount: _specialties.length,
                itemBuilder: (context, index) {
                  final spec = _specialties[index];
                  final isSelected = _selectedSpecialty == spec['name'];
                  return Container(
                    margin: const EdgeInsets.only(right: 8.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedSpecialty = spec['name'];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryTeal : Colors.white,
                          borderRadius: BorderRadius.circular(18.0),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryTeal : AppColors.outlineSoft,
                            width: 1.0,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            spec['name'],
                            style: GoogleFonts.publicSans(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16.0),
            
            // Doctors List from Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                      ),
                    );
                  }
                  
                  List<Map<String, dynamic>> dbDoctors = [];
                  if (snapshot.hasError) {
                    dbDoctors = _staticDoctors;
                  } else if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    dbDoctors = snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      data['uid'] = doc.id;
                      return data;
                    }).toList();
                  } else {
                    dbDoctors = _staticDoctors; // fallback
                  }
                  
                  // Filter list
                  final filtered = dbDoctors.where((doc) {
                    final name = (doc['name'] as String? ?? '').toLowerCase();
                    final specialty = (doc['specialty'] as String? ?? '').toLowerCase();
                    
                    final matchesSearch = name.contains(_searchQuery.toLowerCase()) || 
                        specialty.contains(_searchQuery.toLowerCase());
                    
                    final matchesSpecialty = _selectedSpecialty == "All" || 
                        specialty == _selectedSpecialty.toLowerCase() || 
                        (doc['specialty'] as String? ?? '').toLowerCase() == _selectedSpecialty.toLowerCase();
                        
                    final matchesAvailability = !_filterAvailableToday || (doc['availableToday'] == true);
                    
                    return matchesSearch && matchesSpecialty && matchesAvailability;
                  }).toList();
                  
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        "No doctors found matching criteria.",
                        style: GoogleFonts.publicSans(fontSize: 15.0, color: AppColors.secondaryBodyText),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      return _buildDoctorCard(filtered[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Map<String, dynamic> doc) {
    final name = doc['name'] ?? 'Doctor';
    final specialty = doc['specialty'] ?? 'General Doctor';
    final rating = doc['rating'] ?? 4.8;
    final reviews = doc['reviewsCount'] ?? 0;
    final exp = doc['experienceYears'] ?? 1;
    final fee = doc['consultationFee'] ?? 200;
    final nextSlot = doc['nextAvailableSlot'] ?? 'Today, 16:00';
    final location = doc['location'] ?? 'Casablanca';

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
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
            children: [
              Container(
                width: 52.0,
                height: 52.0,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5ECE9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.user,
                  color: AppColors.primaryTeal,
                  size: 24.0,
                ),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.publicSans(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      "$specialty • $exp Yrs Exp",
                      style: GoogleFonts.publicSans(
                        fontSize: 13.0,
                        color: AppColors.secondaryBodyText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24.0, color: AppColors.divider),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16.0),
                  const SizedBox(width: 4.0),
                  Text(
                    "$rating ($reviews)",
                    style: GoogleFonts.publicSans(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  const Icon(LucideIcons.mapPin, color: AppColors.mutedGrayText, size: 14.0),
                  const SizedBox(width: 4.0),
                  Text(
                    location,
                    style: GoogleFonts.publicSans(
                      fontSize: 13.0,
                      color: AppColors.secondaryBodyText,
                    ),
                  ),
                ],
              ),
              Text(
                "$fee MAD",
                style: GoogleFonts.publicSans(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "NEXT SLOT AVAILABLE",
                    style: GoogleFonts.publicSans(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedGrayText,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    nextSlot,
                    style: GoogleFonts.publicSans(
                      fontSize: 13.0,
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/doctor-details',
                    arguments: doc,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "Book",
                  style: GoogleFonts.publicSans(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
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
