import 'package:flutter/material.dart';
import 'reports_screen.dart';
import 'manage_donors_screen.dart';
import 'blood_inventory_screen.dart';
import 'blood_bank_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_appointments_screen.dart';
import 'analytics_dashboard_screen.dart';
import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Admin Dashboard"),
      body: EnchantedGlowDecorations(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1,
            children: [
              _dashboardCard(
                context,
                title: "Manage Donors",
                icon: Icons.people,
                color: crimson,
                page: const ManageDonorsScreen(),
              ),
              _dashboardCard(
                context,
                title: "Manage Appointments",
                icon: Icons.calendar_month,
                color: Colors.green,
                page: const AdminAppointmentsScreen(),
              ),
              _dashboardCard(
                context,
                title: "Reports",
                icon: Icons.description,
                color: Colors.indigo,
                page: const ReportsScreen(),
              ),
              _dashboardCard(
                context,
                title: "Blood Inventory",
                icon: Icons.bloodtype,
                color: Colors.purple,
                page: const BloodInventoryScreen(),
              ),
              _dashboardCard(
                context,
                title: "Blood Banks",
                icon: Icons.local_hospital,
                color: Colors.blue,
                page: const BloodBankScreen(),
              ),
              _dashboardCard(
                context,
                title: "Emergency Requests",
                icon: Icons.emergency,
                color: Colors.orange,
                page: const AdminRequestsScreen(),
              ),
              _dashboardCard(
                context,
                title: "Analytics",
                icon: Icons.analytics,
                color: Colors.teal,
                page: const AnalyticsDashboardScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dashboardCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: EnchantedCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(
                icon,
                color: color,
                size: 38,
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: obsidian,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}