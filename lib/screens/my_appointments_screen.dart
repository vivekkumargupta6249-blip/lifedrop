import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  Future<void> cancelAppointment(String id) async {
    await FirebaseFirestore.instance
        .collection("appointments")
        .doc(id)
        .update({
      "status": "Cancelled",
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Approved":
        return Colors.green;
      case "Rejected":
        return Colors.red;
      case "Completed":
        return Colors.blue;
      case "Cancelled":
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Please login first"),
        ),
      );
    }

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "My Appointments"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("appointments")
              .where("userId", isEqualTo: user.uid)
              .orderBy("date", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No Appointments Found",
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              );
            }

            final appointments = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final doc = appointments[index];
                final data = doc.data() as Map<String, dynamic>;
                final date = (data["date"] as Timestamp).toDate();
                final status = data["status"] ?? "Pending";

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: EnchantedCard(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.local_hospital, color: crimson),
                            title: Text(data["hospital"], style: const TextStyle(fontWeight: FontWeight.bold, color: obsidian)),
                            subtitle: Text(DateFormat("dd MMM yyyy").format(date), style: const TextStyle(color: slate)),
                          ),
                          const SizedBox(height: 10),
                          Text("Time : ${data["time"]}", style: const TextStyle(color: slate)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Text("Status : ", style: TextStyle(fontWeight: FontWeight.bold, color: obsidian)),
                              Chip(
                                backgroundColor: getStatusColor(status),
                                label: Text(status, style: const TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          if (status == "Pending")
                            EnchantedButton(
                              onPressed: () async {
                                await cancelAppointment(doc.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Appointment Cancelled")),
                                );
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [Icon(Icons.cancel), SizedBox(width: 10), Text("Cancel Appointment")],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}