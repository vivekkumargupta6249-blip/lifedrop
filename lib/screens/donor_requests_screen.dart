import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class DonorRequestsScreen extends StatelessWidget {
  const DonorRequestsScreen({super.key});

  Future<void> updateRequest(
      BuildContext context,
      String requestId,
      String status,
      ) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return;
      }

      DocumentSnapshot donorSnapshot =
      await FirebaseFirestore.instance.collection("users").doc(user.uid).get();

      Map<String, dynamic> donorData =
      donorSnapshot.data() as Map<String, dynamic>;

      await FirebaseFirestore.instance
          .collection("blood_requests")
          .doc(requestId)
          .update({
        "status": status,
        "donorId": user.uid,
        "donorName": donorData["name"] ?? "",
        "donorPhone": donorData["phone"] ?? "",
        "acceptedAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == "accepted"
                ? "Request Accepted ❤️"
                : "Request Rejected",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Emergency Requests"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(currentUser!.uid)
              .snapshots(),
          builder: (context, userSnapshot) {
            if (!userSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            var userData = userSnapshot.data!.data() as Map<String, dynamic>;
            String donorBloodGroup = userData["bloodGroup"] ?? "";

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("blood_requests")
                  .where("bloodGroup", isEqualTo: donorBloodGroup)
                  .where("status", isEqualTo: "pending")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No Matching Blood Requests",
                      style: TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    var data = doc.data() as Map<String, dynamic>;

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
                                  const Icon(Icons.bloodtype, color: crimson),
                                  const SizedBox(width: 10),
                                  Text(
                                    data["bloodGroup"] ?? "",
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: obsidian,
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 15),
                              Text("Patient: ${data["patientName"] ?? ""}", style: const TextStyle(color: slate)),
                              Text("Hospital: ${data["hospital"] ?? ""}", style: const TextStyle(color: slate)),
                              Text("Phone: ${data["phone"] ?? ""}", style: const TextStyle(color: slate)),
                              Text("Units Required: ${data["units"] ?? ""}", style: const TextStyle(color: slate)),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: EnchantedButton(
                                      onPressed: () {
                                        updateRequest(context, doc.id, "accepted");
                                      },
                                      child: const Text("Accept"),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: EnchantedButton(
                                      onPressed: () {
                                        updateRequest(context, doc.id, "rejected");
                                      },
                                      child: const Text("Reject"),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}