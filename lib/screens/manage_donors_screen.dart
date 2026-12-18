import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageDonorsScreen extends StatelessWidget {
  const ManageDonorsScreen({super.key});

  Future<void> updateDonorStatus({
    required BuildContext context,
    required String donorId,
    required String status,
    required bool available,
    required bool verified,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection("donors")
          .doc(donorId)
          .update({
        "status": status,
        "available": available,
        "verified": verified,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Donor $status successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget actionButton({
    required BuildContext context,
    required String donorId,
    required String title,
    required Color color,
    required String status,
    required bool available,
    required bool verified,
    required IconData icon,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
          ),
          icon: Icon(icon, size: 18),
          label: Text(title),
          onPressed: () {
            updateDonorStatus(
              context: context,
              donorId: donorId,
              status: status,
              available: available,
              verified: verified,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Donors"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("donors")
            .orderBy("updatedAt", descending: true)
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
                "No donors found",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];

              Map<String, dynamic> data =
              doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.red.shade100,
                        child: const Icon(
                          Icons.person,
                          color: Colors.red,
                          size: 35,
                        ),
                      ),
                      const SizedBox(height: 15),

                      Text(
                        data["name"] ?? "",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text("Email : ${data["email"] ?? ""}"),
                      Text("Phone : ${data["phone"] ?? ""}"),
                      Text("Blood Group : ${data["bloodGroup"] ?? ""}"),

                      const SizedBox(height: 10),

                      Chip(
                        label: Text(
                          data["status"] ?? "Pending",
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor:
                        data["status"] == "approved"
                            ? Colors.green
                            : data["status"] == "rejected"
                            ? Colors.red
                            : data["status"] == "suspended"
                            ? Colors.orange
                            : Colors.blueGrey,
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          actionButton(
                            context: context,
                            donorId: doc.id,
                            title: "Approve",
                            color: Colors.green,
                            status: "approved",
                            available: true,
                            verified: true,
                            icon: Icons.check,
                          ),
                          actionButton(
                            context: context,
                            donorId: doc.id,
                            title: "Reject",
                            color: Colors.red,
                            status: "rejected",
                            available: false,
                            verified: false,
                            icon: Icons.close,
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          actionButton(
                            context: context,
                            donorId: doc.id,
                            title: "Suspend",
                            color: Colors.orange,
                            status: "suspended",
                            available: false,
                            verified: true,
                            icon: Icons.block,
                          ),
                          actionButton(
                            context: context,
                            donorId: doc.id,
                            title: "Activate",
                            color: Colors.blue,
                            status: "approved",
                            available: true,
                            verified: true,
                            icon: Icons.check_circle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}