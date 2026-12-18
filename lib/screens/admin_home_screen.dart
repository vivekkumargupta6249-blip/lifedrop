import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'manage_users_screen.dart';
import 'manage_requests_screen.dart';
import 'analytics_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "LifeDrop Admin"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: EnchantedPrimaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: crimson.withOpacity(0.4),
                      blurRadius: 24,
                      spreadRadius: 2,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 45),
              ),

              const SizedBox(height: 20),

              const Text(
                "Administrator Dashboard",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: obsidian,
                ),
              ),

              const SizedBox(height: 40),

              EnchantedAdminCard(
                icon: Icons.people,
                title: "Manage Users",
                subtitle: "View all registered users",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageUsersScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              EnchantedAdminCard(
                icon: Icons.bloodtype,
                title: "Manage Requests",
                subtitle: "Approve or reject blood requests",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageRequestsScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              EnchantedAdminCard(
                icon: Icons.bar_chart,
                title: "Analytics",
                subtitle: "View app statistics",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AnalyticsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EnchantedAdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const EnchantedAdminCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return EnchantedCard(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: crimson.withOpacity(0.15),
          child: Icon(icon, color: crimson),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: obsidian,
          ),
        ),
        subtitle: Text(subtitle, style: const TextStyle(color: slate)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}