import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class DonationHistoryScreen extends StatelessWidget {
  const DonationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Please login first"),
        ),
      );
    }

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Donation History"),
      body: EnchantedGlowDecorations(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("donations")
              .where("donorId", isEqualTo: user.uid)
              .orderBy("donationDate", descending: true)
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
                  "No Donation History Found",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              );
            }

            final donations = snapshot.data!.docs;
            DateTime? lastDonation;
            try {
              lastDonation =
                  (donations.first["donationDate"] as Timestamp).toDate();
            } catch (_) {}

            int totalDonations = donations.length;
            int daysRemaining = 0;
            if (lastDonation != null) {
              final nextEligible = lastDonation.add(const Duration(days: 56));
              daysRemaining = nextEligible.difference(DateTime.now()).inDays;
              if (daysRemaining < 0) daysRemaining = 0;
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: EnchantedCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.favorite, color: crimson, size: 60),
                          const SizedBox(height: 10),
                          Text(
                            "Total Donations : $totalDonations",
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: obsidian),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lastDonation == null
                                ? "No donations yet"
                                : "Last Donation : ${DateFormat("dd MMM yyyy").format(lastDonation)}",
                            style: const TextStyle(color: slate),
                          ),
                          const SizedBox(height: 10),
                          Chip(
                            backgroundColor:
                                daysRemaining == 0 ? Colors.green : Colors.orange,
                            label: Text(
                              daysRemaining == 0
                                  ? "Eligible to Donate"
                                  : "$daysRemaining days remaining",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: donations.length,
                    itemBuilder: (context, index) {
                      final data =
                          donations[index].data() as Map<String, dynamic>;
                      final date =
                          (data["donationDate"] as Timestamp).toDate();

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 8),
                        child: EnchantedCard(
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.transparent,
                              child: Icon(Icons.bloodtype, color: crimson),
                            ),
                            title: Text(data["hospital"] ?? "Unknown Hospital"),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Blood Group : ${data["bloodGroup"]}"),
                                Text("Units : ${data["units"]}"),
                                Text(
                                    "Date : ${DateFormat("dd MMM yyyy").format(date)}"),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}