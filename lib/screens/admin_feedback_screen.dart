import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AdminFeedbackScreen extends StatelessWidget {
  const AdminFeedbackScreen({super.key});

  Future<void> _deleteFeedback(
      BuildContext context,
      String documentId,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection("feedback")
          .doc(documentId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Feedback deleted successfully."),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildStars(int rating) {
    return Row(
      children: List.generate(
        5,
            (index) => Icon(
          index < rating
              ? Icons.star
              : Icons.star_border,
          color: gold,
          size: 18,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "User Feedback"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("feedback")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text("Something went wrong.", style: TextStyle(color: Colors.white70)),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final feedbacks = snapshot.data?.docs ?? [];

            if (feedbacks.isEmpty) {
              return const Center(
                child: Text(
                  "No feedback available.",
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: feedbacks.length,
              itemBuilder: (context, index) {
                final doc = feedbacks[index];
                final data = doc.data() as Map<String, dynamic>;

                final Timestamp? timestamp = data["createdAt"] as Timestamp?;

                final date = timestamp == null
                    ? "Unknown"
                    : DateFormat(
                  "dd MMM yyyy, hh:mm a",
                ).format(
                  timestamp.toDate(),
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: EnchantedCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: crimson.withOpacity(0.15),
                                child: const Icon(Icons.person, color: crimson),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data["name"] ?? "",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                        color: obsidian,
                                      ),
                                    ),
                                    Text(
                                      data["email"] ?? "",
                                      style: const TextStyle(color: slate),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: crimson),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text("Delete Feedback"),
                                        content: const Text(
                                          "Are you sure you want to delete this feedback?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context, false);
                                            },
                                            child: const Text("Cancel"),
                                          ),
                                          EnchantedButton(
                                            onPressed: () {
                                              Navigator.pop(context, true);
                                            },
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      );
                                    },
                                  );

                                  if (confirm == true && context.mounted) {
                                    _deleteFeedback(context, doc.id);
                                  }
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          _buildStars(
                            (data["rating"] ?? 0) as int,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            data["feedback"] ?? "",
                            style: const TextStyle(fontSize: 16, color: obsidian),
                          ),

                          const SizedBox(height: 12),

                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              date,
                              style: const TextStyle(color: slate, fontSize: 12),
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