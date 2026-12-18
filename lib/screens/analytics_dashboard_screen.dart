import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AnalyticsDashboardScreen extends StatelessWidget {
  const AnalyticsDashboardScreen({super.key});

  Future<Map<String, int>> loadAnalytics() async {
    final users = await FirebaseFirestore.instance.collection("users").get();
    final donors = await FirebaseFirestore.instance
        .collection("users")
        .where("role", isEqualTo: "donor")
        .get();
    final requests = await FirebaseFirestore.instance.collection("blood_requests").get();
    final appointments = await FirebaseFirestore.instance.collection("appointments").get();
    final inventory = await FirebaseFirestore.instance.collection("blood_inventory").get();

    int totalUnits = 0;
    for (var doc in inventory.docs) {
      final data = doc.data();
      if (data["units"] != null) {
        totalUnits += (data["units"] as num).toInt();
      }
    }

    return {
      "users": users.docs.length,
      "donors": donors.docs.length,
      "requests": requests.docs.length,
      "appointments": appointments.docs.length,
      "units": totalUnits,
    };
  }

  Widget dashboardCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return EnchantedCard(
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 140,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 45, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: obsidian,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: slate),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Analytics Dashboard"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: FutureBuilder<Map<String, int>>(
          future: loadAnalytics(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!;

            return GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(15),
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                dashboardCard("Registered Users", data["users"].toString(), Icons.people, Colors.blue),
                dashboardCard("Registered Donors", data["donors"].toString(), Icons.favorite, Colors.red),
                dashboardCard("Blood Requests", data["requests"].toString(), Icons.emergency, Colors.orange),
                dashboardCard("Appointments", data["appointments"].toString(), Icons.calendar_month, Colors.green),
                dashboardCard("Blood Units", data["units"].toString(), Icons.bloodtype, Colors.purple),
              ],
            );
          },
        ),
      ),
    );
  }
}