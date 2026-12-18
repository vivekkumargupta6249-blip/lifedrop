import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return Colors.green;
      case "rejected":
        return Colors.red;
      case "pending":
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return Icons.check_circle;
      case "rejected":
        return Icons.cancel;
      case "pending":
        return Icons.access_time;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Notifications"),
      body: EnchantedGlowDecorations(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("blood_requests")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No notifications available",
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              );
            }

            final requests = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final data = requests[index].data() as Map<String, dynamic>;
                final status = data["status"] ?? "pending";

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: EnchantedCard(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: getStatusColor(status),
                        child: Icon(getStatusIcon(status), color: Colors.white),
                      ),
                      title: Text(
                        data["patientName"] ?? "Unknown Patient",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: obsidian),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Blood Group: ${data["bloodGroup"] ?? "-"}", style: TextStyle(color: slate)),
                          Text("Hospital: ${data["hospital"] ?? "-"}", style: TextStyle(color: slate)),
                          Text(
                            "Status: ${status.toUpperCase()}",
                            style: TextStyle(color: getStatusColor(status).withOpacity(0.8)),
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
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