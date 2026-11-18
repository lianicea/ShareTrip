import 'package:flutter/material.dart';

import '../users/user_management_page.dart';
import '../verification/driver_verification_page.dart';
import '../rides/ride_management_page.dart';
import '../routes/route_fare_page.dart';
import '../ratings/ratings_feedback_page.dart';
import '../complaints/complaints_safety_reports_page.dart';
import '../notifications/notifications_announcements_page.dart';
import '../analytics/reports_analytics_page.dart';
import '../settings/admin_settings_page.dart';

const Color primaryPurple = Color(0xFF6935DC);
const Color backgroundColor = Color(0xFFF7F6FC);

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  void showComingSoon(BuildContext context, String page) {
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$page page will be developed next.'),
      ),
    );
  }


Widget drawerItem(
  BuildContext context,
  IconData icon,
  String title,
) {
  return ListTile(
    leading: Icon(
      icon,
      color: Colors.black54,
    ),

    title: Text(
      title,
      style: const TextStyle(
        fontSize: 14,
      ),
    ),

    trailing: const Icon(
      Icons.chevron_right,
      size: 18,
      color: Colors.grey,
    ),

    onTap: () {
      // Close navigation drawer first
      Navigator.pop(context);

      if (title == 'User Management') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const UserManagementPage(),
          ),
        );
      }

      else if (title == 'Driver Verification') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DriverVerificationPage(),
          ),
        );
      }

      else if (title == 'Ride Management') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RideManagementPage(),
          ),
        );
      }

      else if (title == 'Route & Fare Management') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RouteFarePage(),
          ),
        );
      }

      else if (title == 'Ratings & Feedback') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RatingsFeedbackPage(),
          ),
        );
      }

      else if (title == 'Complaints & Safety Reports') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ComplaintsSafetyReportsPage(),
          ),
        );
      }

      else if (title == 'Notifications & Announcements') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const NotificationsAnnouncementsPage(),
          ),
        );
      }

      else if (title == 'Reports & Analytics') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ReportsAnalyticsPage(),
          ),
        );
      }

      else if (title == 'Settings') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminSettingsPage(),
          ),
        );
      }

      else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$title page will be developed next.',
            ),
          ),
        );
      }
    },
  );
}


@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ADMIN NAVIGATION DRAWER
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF17132F),
                      Color(0xFF45228F),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: const [
                    Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                      size: 42,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'ShareTrip',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Administrator Panel',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.dashboard,
                        color: primaryPurple,
                      ),
                      title: const Text(
                        'Dashboard',
                        style: TextStyle(
                          color: primaryPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      selected: true,
                      selectedTileColor:
                          const Color(0xFFF0EAFF),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),

                    drawerItem(
                      context,
                      Icons.people_outline,
                      'User Management',
                    ),

                    drawerItem(
                      context,
                      Icons.verified_user_outlined,
                      'Driver Verification',
                    ),

                    drawerItem(
                      context,
                      Icons.directions_car_outlined,
                      'Ride Management',
                    ),

                    drawerItem(
                      context,
                      Icons.map_outlined,
                      'Route & Fare Management',
                    ),

                    drawerItem(
                      context,
                      Icons.star_outline,
                      'Ratings & Feedback',
                    ),

                    drawerItem(
                      context,
                      Icons.report_problem_outlined,
                      'Complaints & Safety Reports',
                    ),

                    drawerItem(
                      context,
                      Icons.notifications_outlined,
                      'Notifications & Announcements',
                    ),

                    drawerItem(
                      context,
                      Icons.bar_chart,
                      'Reports & Analytics',
                    ),

                    drawerItem(
                      context,
                      Icons.settings_outlined,
                      'Settings',
                    ),
                  ],
                ),
              ),

              const Divider(),

              ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // DASHBOARD CONTENT
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Good morning, Admin!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Here is your ShareTrip system overview.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'System Overview',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            
                GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.55,

                children: const [
                    StatCard(
                    title: 'Total Students',
                    value: '0',
                    icon: Icons.school_outlined,
                    ),

                    StatCard(
                    title: 'Total Drivers',
                    value: '0',
                    icon: Icons.directions_car_outlined,
                    ),

                    StatCard(
                    title: 'Active Rides',
                    value: '0',
                    icon: Icons.location_on_outlined,
                    ),

                    StatCard(
                    title: 'Pending Verification',
                    value: '0',
                    icon: Icons.verified_user_outlined,
                    ),
                ],
                ),

                            const SizedBox(height: 25),

                            const Text(
                            'Campus Mobility, Simplified.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                            ),
                            ),
                        ],
                        ),
                    ),
                    );
                }
            }

// DASHBOARD STATISTICS CARD


class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EAFF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: primaryPurple,
              size: 19,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF24213A),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    height: 1.2,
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


// RECENT ACTIVITY ITEM

class ActivityItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const ActivityItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFF0EAFF),
        child: Icon(
          icon,
          color: primaryPurple,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
    );
  }
}
