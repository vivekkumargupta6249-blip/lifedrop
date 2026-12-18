import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class MatchedDonorsScreen extends StatelessWidget {
  final String bloodGroup;

  const MatchedDonorsScreen({
    super.key,
    required this.bloodGroup,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Matched Donors"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .where("bloodGroup", isEqualTo: bloodGroup)
              .where("role", isEqualTo: "donor")
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No donors available for this blood group",
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              );
            }

            final donors = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: donors.length,
              itemBuilder: (context, index) {
                final data = donors[index].data() as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EnchantedCard(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: crimson.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person, color: crimson),
                      ),
                      title: Text(
                        data["name"] ?? "Unknown",
                        style: const TextStyle(fontWeight: FontWeight.w800, color: obsidian),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text("Blood: ${data["bloodGroup"]}", style: const TextStyle(color: slate)),
                          Text("Phone: ${data["phone"]}", style: const TextStyle(color: slate)),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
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