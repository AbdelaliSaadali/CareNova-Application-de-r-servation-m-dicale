import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/carenova_logo.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/services/auth_service.dart';
import '../patient/patient_shell.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  String _selectedSpecialty = "All";
  String _searchQuery = "";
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

  // Static fallback doctors
  final List<Map<String, dynamic>> _fallbackDoctors = [
    {
      "uid": "fallback1",
      "name": "Dr. Catherine Hayes",
      "specialty": "Cardiology",
      "rating": 4.9,
      "reviewsCount": 124,
      "availability": "Today, 16:00",
      "consultationFee": 250,
      "bio": "Experienced cardiologist specializing in preventative care and heart health.",
    },
    {
      "uid": "fallback2",
      "name": "Dr. Marcus Vance",
      "specialty": "Neurology",
      "rating": 4.8,
      "reviewsCount": 98,
      "availability": "Tomorrow, 10:30",
      "consultationFee": 300,
      "bio": "Board-certified neurologist focusing on migraine therapies and neuromuscular disorders.",
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  Stream<DocumentSnapshot?> _getProfileStream() {
    final user = AuthService.currentUser;
    if (user == null) {
      return Stream.value(null);
    }
    try {
      return FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots();
    } catch (e) {
      return Stream.value(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot?>(
      stream: _getProfileStream(),
      builder: (context, snapshot) {
        String userName = "Patient";
        
        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null) {
            userName = data['name'] ?? userName;
          }
        } else {
          final user = AuthService.currentUser;
          if (user != null && user.displayName != null) {
            userName = user.displayName!;
          }
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: _buildHomeTab(userName),
          ),
        );
      },
    );
  }


  Widget _buildHomeTab(String userName) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20.0),
          
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome back,",
                    style: GoogleFonts.publicSans(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryBodyText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    userName,
                    style: GoogleFonts.publicSans(
                      fontSize: 26.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.bell, color: AppColors.primaryText),
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                  ),
                  const SizedBox(width: 8.0),
                  const CareNovaLogo(
                    size: 56.0,
                    iconSizeOverride: 28.0,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          // Search Bar
          Container(
            height: 58.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppColors.outlineSoft, width: 1.0),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8.0,
                  offset: Offset(0, 2),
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
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: GoogleFonts.publicSans(
                      fontSize: 16.0,
                      color: AppColors.primaryText,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search doctor, specialty...",
                      hintStyle: GoogleFonts.publicSans(
                        fontSize: 16.0,
                        color: AppColors.mutedGrayText,
                      ),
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
          const SizedBox(height: 24.0),

          // Specialties chips list
          Text(
            "Specialties",
            style: GoogleFonts.publicSans(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12.0),

          SizedBox(
            height: 48.0,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _specialties.length,
              itemBuilder: (context, index) {
                final spec = _specialties[index];
                final isSelected = _selectedSpecialty == spec['name'];
                return Container(
                  margin: const EdgeInsets.only(right: 12.0),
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
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryTeal : AppColors.outlineSoft,
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            spec['icon'],
                            size: 16.0,
                            color: isSelected ? Colors.white : AppColors.primaryTeal,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            spec['name'],
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 28.0),

          // Upcoming Appointment Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Upcoming Appointment",
                style: GoogleFonts.publicSans(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              GestureDetector(
                onTap: () => context.findAncestorStateOfType<PatientShellState>()?.setTab(2),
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

          // Real upcoming appointment StreamBuilder
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('appointments')
                .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                .where('status', isEqualTo: 'accepted')
                .snapshots(),
            builder: (context, apptSnapshot) {
              Map<String, dynamic>? nextAppt;
              if (apptSnapshot.hasData && apptSnapshot.data!.docs.isNotEmpty) {
                // sort programmatically by date
                final sorted = apptSnapshot.data!.docs;
                sorted.sort((a, b) => ((a.data() as Map)['date'] ?? '').compareTo((b.data() as Map)['date'] ?? ''));
                nextAppt = sorted.first.data() as Map<String, dynamic>?;
              }

              if (nextAppt == null) {
                return GlassCard(
                  padding: const EdgeInsets.all(20.0),
                  borderRadius: 16.0,
                  child: Row(
                    children: [
                      const Icon(LucideIcons.calendarDays, color: AppColors.primaryTeal, size: 28.0),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "No Upcoming Appointments",
                              style: GoogleFonts.publicSans(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              "Find a doctor and book a slot.",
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
                );
              }

              final docName = nextAppt['doctorName'] ?? 'Doctor';
              final spec = nextAppt['specialty'] ?? 'General Doctor';
              final date = nextAppt['date'] ?? '';
              final time = nextAppt['time'] ?? '';
              final visitType = nextAppt['visitType'] ?? 'In clinic';

              return GlassCard(
                padding: const EdgeInsets.all(20.0),
                borderRadius: 16.0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56.0,
                      height: 56.0,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3ECE9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.user,
                        color: AppColors.primaryTeal,
                        size: 28.0,
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            docName,
                            style: GoogleFonts.publicSans(
                              fontSize: 18.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            "$spec • $visitType",
                            style: GoogleFonts.publicSans(
                              fontSize: 14.0,
                              color: AppColors.secondaryBodyText,
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9F3F2),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.calendar,
                                  color: AppColors.primaryTeal,
                                  size: 15.0,
                                ),
                                const SizedBox(width: 8.0),
                                Text(
                                  "$date at $time",
                                  style: GoogleFonts.publicSans(
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryTeal,
                                  ),
                                ),
                              ],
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
          const SizedBox(height: 28.0),

          // Recommended Doctors
          Text(
            "Recommended Doctors",
            style: GoogleFonts.publicSans(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12.0),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
            builder: (context, docSnapshot) {
              List<Map<String, dynamic>> dbDoctors = [];
              if (docSnapshot.hasError) {
                dbDoctors = _fallbackDoctors;
              } else if (docSnapshot.hasData && docSnapshot.data!.docs.isNotEmpty) {
                dbDoctors = docSnapshot.data!.docs.map((d) {
                  final m = d.data() as Map<String, dynamic>;
                  m['uid'] = d.id;
                  return m;
                }).toList();
              } else {
                dbDoctors = _fallbackDoctors;
              }

              final filteredDoctors = dbDoctors.where((doc) {
                final matchesSpecialty = _selectedSpecialty == "All" || 
                    (doc['specialty'] as String).toLowerCase() == _selectedSpecialty.toLowerCase();
                final matchesSearch = (doc['name'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (doc['specialty'] as String).toLowerCase().contains(_searchQuery.toLowerCase());
                return matchesSpecialty && matchesSearch;
              }).toList();

              if (filteredDoctors.isEmpty) {
                return Container(
                  height: 120.0,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: AppColors.outlineSoft),
                  ),
                  child: Text(
                    "No doctors found matching criteria.",
                    style: GoogleFonts.publicSans(color: AppColors.mutedGrayText),
                  ),
                );
              }

              return SizedBox(
                height: 200.0,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredDoctors.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDoctors[index];
                    final fee = doc['consultationFee'] ?? 200;
                    final nextSlot = doc['nextAvailableSlot'] ?? 'Today, 16:00';
                    final rating = doc['rating'] ?? 4.8;
                    final reviews = doc['reviewsCount'] ?? 0;

                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed('/doctor-details', arguments: doc);
                      },
                      child: Container(
                        width: 270.0,
                        margin: const EdgeInsets.only(right: 16.0, bottom: 8.0),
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
                                  width: 48.0,
                                  height: 48.0,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFECE5E9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    LucideIcons.user,
                                    color: AppColors.primaryTeal,
                                    size: 22.0,
                                  ),
                                ),
                                const SizedBox(width: 12.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (doc['specialty'] as String).toUpperCase(),
                                        style: GoogleFonts.publicSans(
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryTeal,
                                          letterSpacing: 1.2,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2.0),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, color: Colors.amber, size: 14.0),
                                          const SizedBox(width: 4.0),
                                          Text(
                                            "$rating ($reviews)",
                                            style: GoogleFonts.publicSans(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.mutedGrayText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              doc['name'] ?? 'Doctor',
                              style: GoogleFonts.publicSans(
                                fontSize: 17.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              "Next open: $nextSlot",
                              style: GoogleFonts.publicSans(
                                fontSize: 13.0,
                                color: AppColors.secondaryBodyText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "$fee MAD / visit",
                                  style: GoogleFonts.publicSans(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTeal,
                                    borderRadius: BorderRadius.circular(6.0),
                                  ),
                                  child: Text(
                                    "Book",
                                    style: GoogleFonts.publicSans(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 28.0),

          // Nearby Clinics Layout (static list but styled nicely)
          Text(
            "Nearby Clinics",
            style: GoogleFonts.publicSans(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12.0),

          _buildNearbyClinicsList(),
          const SizedBox(height: 36.0),
        ],
      ),
    );
  }

  Widget _buildNearbyClinicsList() {
    final List<Map<String, dynamic>> clinics = [
      {
        "name": "CareNova Casablanca Hub",
        "address": "15 Boulevard d'Anfa, Casablanca",
        "distance": "0.8 km",
        "rating": 4.9,
      },
      {
        "name": "Anfa Medical Gardens",
        "address": "120 Boulevard Zerktouni, Casablanca",
        "distance": "1.7 km",
        "rating": 4.7,
      },
      {
        "name": "Maârif Health Center",
        "address": "45 Rue Jean Jaurès, Casablanca",
        "distance": "3.2 km",
        "rating": 4.6,
      }
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: clinics.length,
      itemBuilder: (context, index) {
        final clinic = clinics[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.outlineSoft, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                width: 44.0,
                height: 44.0,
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
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinic['name'],
                      style: GoogleFonts.publicSans(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      clinic['address'],
                      style: GoogleFonts.publicSans(
                        fontSize: 13.0,
                        color: AppColors.secondaryBodyText,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14.0),
                        const SizedBox(width: 4.0),
                        Text(
                          "${clinic['rating']}",
                          style: GoogleFonts.publicSans(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Text(
                          clinic['distance'],
                          style: GoogleFonts.publicSans(
                            fontSize: 13.0,
                            color: AppColors.mutedGrayText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
