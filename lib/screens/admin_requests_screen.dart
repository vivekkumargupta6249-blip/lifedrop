import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  Future<void> updateStatus(
      String id,
      String status,
      BuildContext context,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection("blood_requests")
          .doc(id)
          .update({"status": status});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Request $status")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case "accepted":
        return Colors.green;
      case "rejected":
        return Colors.red;
      case "completed":
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Blood Requests"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("blood_requests")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No blood requests found",
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              );
            }

            final requests = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final doc = requests[index];
                final data = doc.data() as Map<String, dynamic>;
                final status = data["status"] ?? "pending";

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: EnchantedCard(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.bloodtype, color: crimson, size: 28),
                              const SizedBox(width: 10),
                              Text(
                                data["bloodGroup"] ?? "",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: obsidian,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text("Patient: ${data["patientName"] ?? ""}", style: const TextStyle(color: slate)),
                          Text("Hospital: ${data["hospital"] ?? ""}", style: const TextStyle(color: slate)),
                          Text("Phone: ${data["phone"] ?? ""}", style: const TextStyle(color: slate)),
                          Text("Units: ${data["units"] ?? ""}", style: const TextStyle(color: slate)),
                          const SizedBox(height: 10),
                          Chip(
                            backgroundColor: statusColor(status),
                            label: Text(
                              status.toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "accepted", context);
                                },
                                child: const Text("Accept"),
                              ),
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "rejected", context);
                                },
                                child: const Text("Reject"),
                              ),
                              EnchantedButton(
                                onPressed: () {
                                  updateStatus(doc.id, "completed", context);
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