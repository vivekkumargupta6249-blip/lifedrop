import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'donation_history_screen.dart';
import 'profile_screen.dart';
import 'blood_search_screen.dart';
import 'emergency_request_screen.dart';
import 'donor_requests_screen.dart';
import 'donor_map_screen.dart';
import 'accepted_donor_screen.dart';
import 'donor_registration_screen.dart';
import 'login_screen.dart';
import 'appointment_booking_screen.dart';
import 'my_appointments_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Please login first"),
        ),
      );
    }

    return Scaffold(
      drawer: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: isDark ? EnchantedDarkSurfaceGradient : EnchantedSurfaceGradient,
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: EnchantedPrimaryGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.bloodtype, size: 40, color: Color(0xFFDC143C)),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "LifeDrop",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _drawerItem(
                context,
                icon: Icons.person_outline,
                title: "My Profile",
                page: const ProfileScreen(),
              ),
              _drawerItem(
                context,
                icon: Icons.event_note,
                title: "My Appointments",
                page: const MyAppointmentsScreen(),
              ),
              _drawerItem(
                context,
                icon: Icons.calendar_month,
                title: "Book Appointment",
                page: const AppointmentBookingScreen(),
              ),
              _drawerItem(
                context,
                icon: Icons.history,
                title: "Donation History",
                page: const DonationHistoryScreen(),
              ),
              _drawerItem(
                context,
                icon: Icons.settings_outlined,
                title: "Settings",
                page: const SettingsScreen(),
              ),
              _drawerItem(
                context,
                icon: Icons.favorite_border,
                title: "Accepted Donors",
                page: const AcceptedDonorScreen(),
              ),
              const Divider(indent: 20, endIndent: 20),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  "Logout",
                  style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red),
                ),
                onTap: () => logout(context),
              ),
            ],
          ),
        ),
      ),
      appBar: enchantedAppBar(
        context: context,
        title: "LifeDrop",
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("No new notifications")),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(seconds: 1));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Welcome Banner Stream
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(user.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    String name = "User";
                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data = snapshot.data!.data() as Map<String, dynamic>;
                      name = data["name"] ?? "User";
                    }

                    return EnchantedHero(
                      title: "Welcome, $name ❤️",
                      subtitle: "Your contribution saves lives every single day.",
                      icon: Icons.favorite,
                    );
                  },
                ),

                const SizedBox(height: 25),

                // Grid of Enchanted Action Cards
                _buildActionCard(
                  context,
                  icon: Icons.search,
                  title: "Find Blood",
                  subtitle: "Search compatible blood donors nearby",
                  color: Colors.blue,
                  page: const BloodSearchScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.volunteer_activism,
                  title: "Donate Blood",
                  subtitle: "View urgent emergency requests",
                  color: Colors.red,
                  page: const DonorRequestsScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.bloodtype,
                  title: "Become a Donor",
                  subtitle: "Register your profile as a blood donor",
                  color: Colors.purple,
                  page: const DonorRegistrationScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.emergency,
                  title: "Emergency Request",
                  subtitle: "Request blood instantly with alerts",
                  color: Colors.orange,
                  page: const EmergencyRequestScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.map_outlined,
                  title: "Nearby Donors Map",
                  subtitle: "Locate donors in real-time around you",
                  color: Colors.teal,
                  page: const DonorMapScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.calendar_month,
                  title: "Book Appointment",
                  subtitle: "Schedule your next blood donation",
                  color: Colors.green,
                  page: const AppointmentBookingScreen(),
                ),

                _buildActionCard(
                  context,
                  icon: Icons.person_outline,
                  title: "My Profile",
                  subtitle: "Manage account and location details",
                  color: Colors.indigo,
                  page: const ProfileScreen(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFDC143C)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Widget page,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: EnchantedCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => page),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}