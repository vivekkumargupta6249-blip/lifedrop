import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AdminAppointmentsScreen extends StatelessWidget {
  const AdminAppointmentsScreen({super.key});

  Future<void> updateStatus(
      String id,
      String status,
      BuildContext context,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection("appointments")
          .doc(id)
          .update({
        "status": status,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Appointment $status"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Color statusColor(String status) {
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

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Manage Appointments"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("appointments")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No appointments found",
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
                final status = data["status"] ?? "Pending";

                DateTime? date;
                if (data["date"] != null) {
                  date = (data["date"] as Timestamp).toDate();
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: EnchantedCard(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data["hospital"] ?? "Hospital",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: obsidian,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text("User ID : ${data["userId"]}", style: const TextStyle(color: slate)),
                          Text("Time : ${data["time"]}", style: const TextStyle(color: slate)),
                          if (date != null)
                            Text(
                              "Date : ${DateFormat("dd MMM yyyy").format(date)}",
                              style: const TextStyle(color: slate),
                            ),
                          const SizedBox(height: 10),
                          Chip(
                            backgroundColor: statusColor(status),
                            label: Text(status, style: const TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(height: 15),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "Approved", context);
                                },
                                child: const Text("Approve"),
                              ),
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "Rejected", context);
                                },
                                child: const Text("Reject"),
                              ),
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "Completed", context);
                                },
                                child: const Text("Complete"),
                              ),
                            ],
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