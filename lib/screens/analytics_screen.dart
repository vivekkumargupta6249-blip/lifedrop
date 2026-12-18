import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  Future<int> getCount(String collection) async {
    final snapshot = await FirebaseFirestore.instance.collection(collection).get();
    return snapshot.docs.length;
  }

  Future<int> getRequestCount(String status) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("blood_requests")
        .where("status", isEqualTo: status)
        .get();
    return snapshot.docs.length;
  }

  Future<int> getDonorCount() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("role", isEqualTo: "donor")
        .get();
    return snapshot.docs.length;
  }

  Widget buildCard(
      String title,
      IconData icon,
      Color color,
      Future<int> future,
      ) {
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        int value = snapshot.data ?? 0;

        return EnchantedCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withOpacity(.15),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, color: slate)),
                      const SizedBox(height: 5),
                      snapshot.connectionState == ConnectionState.waiting
                          ? const CircularProgressIndicator()
                          : Text(
                              value.toString(),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: obsidian,
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Analytics Dashboard"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              buildCard("Total Users", Icons.people, Colors.blue, getCount("users")),
              buildCard("Total Donors", Icons.volunteer_activism, Colors.green, getDonorCount()),
              buildCard("Blood Requests", Icons.bloodtype, Colors.red, getCount("blood_requests")),
              buildCard("Accepted Requests", Icons.check_circle, Colors.green, getRequestCount("accepted")),
              buildCard("Pending Requests", Icons.pending_actions, Colors.orange, getRequestCount("pending")),
              buildCard("Rejected Requests", Icons.cancel, Colors.red, getRequestCount("rejected")),
            ],
          ),
        ),
      ),
    );
  }
}