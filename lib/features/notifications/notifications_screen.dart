import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _prefReminders = true;
  bool _prefTransit = true;
  bool _prefConfirmations = true;
  bool _prefsLoaded = false;

  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Static mock notifications for fallback / display
  final List<Map<String, dynamic>> _mockNotifications = [
    {
      'id': 'mock1',
      'title': 'Appointment Confirmed',
      'body': 'Dr. Catherine Hayes confirmed your request for tomorrow at 16:00.',
      'type': 'confirmation',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
    },
    {
      'id': 'mock2',
      'title': 'Time to Leave (Transit Alert)',
      'body': 'Traffic is light on Boulevard d\'Anfa. Leave now to arrive on time for your 16:00 appointment.',
      'type': 'transit',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 4))),
    },
    {
      'id': 'mock3',
      'title': 'Health Reminder',
      'body': 'Check-in: Remember to complete your wellness check questionnaire.',
      'type': 'reminder',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _prefReminders = prefs.getBool('pref_reminders') ?? true;
        _prefTransit = prefs.getBool('pref_transit') ?? true;
        _prefConfirmations = prefs.getBool('pref_confirmations') ?? true;
        _prefsLoaded = true;
      });
    } catch (e) {
      debugPrint("SharedPreferences load error: $e");
      setState(() {
        _prefsLoaded = true;
      });
    }
  }

  Future<void> _savePreference(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint("SharedPreferences save error: $e");
    }
  }

  Future<void> _clearAllNotifications() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final query = await FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: _currentUid)
          .get();

      for (var doc in query.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Cleared all notifications"),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error clearing notifications: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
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
          "Notifications",
          style: GoogleFonts.publicSans(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
            fontSize: 20.0,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _clearAllNotifications,
            child: Text(
              "Clear All",
              style: GoogleFonts.publicSans(
                color: AppColors.primaryTeal,
                fontWeight: FontWeight.w600,
                fontSize: 14.0,
              ),
            ),
          ),
          const SizedBox(width: 8.0),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Preference Toggle Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Alert Preferences",
                      style: GoogleFonts.publicSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.outlineSoft),
                      ),
                      child: Column(
                        children: [
                          _buildPrefSwitch(
                            title: "Appointment Reminders",
                            subtitle: "Receive alerts 24h & 1h prior to slot",
                            value: _prefReminders,
                            onChanged: (val) {
                              setState(() => _prefReminders = val);
                              _savePreference('pref_reminders', val);
                            },
                          ),
                          const Divider(height: 1.0, indent: 20, endIndent: 20),
                          _buildPrefSwitch(
                            title: "Smart Transit Advisories",
                            subtitle: "Get reminders on when to leave for clinic",
                            value: _prefTransit,
                            onChanged: (val) {
                              setState(() => _prefTransit = val);
                              _savePreference('pref_transit', val);
                            },
                          ),
                          const Divider(height: 1.0, indent: 20, endIndent: 20),
                          _buildPrefSwitch(
                            title: "Status Confirmations",
                            subtitle: "Updates on bookings/reschedule statuses",
                            value: _prefConfirmations,
                            onChanged: (val) {
                              setState(() => _prefConfirmations = val);
                              _savePreference('pref_confirmations', val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32.0),
                    Text(
                      "History Log",
                      style: GoogleFonts.publicSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Notifications List
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('userId', isEqualTo: _currentUid)
                  .snapshots(),
              builder: (context, snapshot) {
                List<Map<String, dynamic>> items = [];

                if (snapshot.hasError) {
                  items = _mockNotifications;
                } else if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  items = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    data['id'] = doc.id;
                    return data;
                  }).toList();
                  // Sort newest first
                  items.sort((a, b) => ((b['createdAt'] as Timestamp?) ?? Timestamp.now())
                      .compareTo((a['createdAt'] as Timestamp?) ?? Timestamp.now()));
                } else {
                  items = _mockNotifications;
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return _buildNotificationCard(items[index]);
                      },
                      childCount: items.length,
                    ),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 30.0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrefSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.publicSans(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  subtitle,
                  style: GoogleFonts.publicSans(
                    fontSize: 12.0,
                    color: AppColors.secondaryBodyText,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: AppColors.primaryTeal,
            onChanged: _prefsLoaded ? onChanged : null,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final title = item['title'] ?? 'Notification';
    final body = item['body'] ?? '';
    final type = item['type'] ?? 'reminder';
    final timestamp = item['createdAt'] as Timestamp?;
    
    String timeText = '';
    if (timestamp != null) {
      final date = timestamp.toDate();
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 60) {
        timeText = "${diff.inMinutes}m ago";
      } else if (diff.inHours < 24) {
        timeText = "${diff.inHours}h ago";
      } else {
        timeText = "${diff.inDays}d ago";
      }
    }

    IconData icon;
    Color iconColor;
    Color iconBg;

    switch (type) {
      case 'confirmation':
      case 'booking_request':
        icon = LucideIcons.calendarCheck2;
        iconColor = AppColors.primaryTeal;
        iconBg = const Color(0xFFE9F3F2);
        break;
      case 'transit':
        icon = LucideIcons.mapPin;
        iconColor = const Color(0xFFD97706); // Muted orange
        iconBg = const Color(0xFFFEF3C7);
        break;
      case 'reminder':
      default:
        icon = LucideIcons.bellRing;
        iconColor = const Color(0xFF7C3AED); // Muted purple
        iconBg = const Color(0xFFF3E8FF);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outlineSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22.0),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.publicSans(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                    Text(
                      timeText,
                      style: GoogleFonts.publicSans(
                        fontSize: 11.0,
                        color: AppColors.mutedGrayText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  body,
                  style: GoogleFonts.publicSans(
                    fontSize: 13.0,
                    color: AppColors.secondaryBodyText,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
