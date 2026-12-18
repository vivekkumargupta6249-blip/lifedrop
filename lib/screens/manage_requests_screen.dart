import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class ManageRequestsScreen extends StatefulWidget {
  const ManageRequestsScreen({super.key});

  @override
  State<ManageRequestsScreen> createState() => _ManageRequestsScreenState();
}

class _ManageRequestsScreenState extends State<ManageRequestsScreen> {
  String search = "";
  String filter = "All";

  Future<void> updateStatus(String id, String status) async {
    await FirebaseFirestore.instance
        .collection("blood_requests")
        .doc(id)
        .update({"status": status});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Request marked as $status")),
      );
    }
  }

  Future<void> deleteRequest(String id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Request"),
        content: const Text("Are you sure you want to delete this request?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          EnchantedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection("blood_requests").doc(id).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Request deleted")),
        );
      }
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Manage Requests"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: EnchantedCard(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search patient name",
                    prefixIcon: const Icon(Icons.search, color: crimson),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() => search = value);
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: EnchantedCard(
                child: DropdownButtonFormField<String>(
                  value: filter,
                  decoration: const InputDecoration(
                    labelText: "Filter Status",
                    border: InputBorder.none,
                  ),
                  items: const [
                    DropdownMenuItem(value: "All", child: Text("All")),
                    DropdownMenuItem(value: "pending", child: Text("Pending")),
                    DropdownMenuItem(value: "accepted", child: Text("Accepted")),
                    DropdownMenuItem(value: "rejected", child: Text("Rejected")),
                  ],
                  onChanged: (value) {
                    setState(() => filter = value!);
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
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
                      child: Text("No requests found", style: TextStyle(fontSize: 18, color: Colors.white70)),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final patient = data["patientName"] ?? "";
                      final status = data["status"] ?? "pending";

                      if (search.isNotEmpty &&
                          !patient.toLowerCase().contains(search.toLowerCase())) {
                        return const SizedBox();
                      }

                      if (filter != "All" && status != filter) {
                        return const SizedBox();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EnchantedCard(
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.bloodtype, color: crimson),
                                    const SizedBox(width: 8),
                                    Text(
                                      data["bloodGroup"] ?? "",
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: obsidian,
                                      ),
                                    ),
                                    const Spacer(),
                                    Chip(
                                      backgroundColor: statusColor(status),
                                      label: Text(
                                        status.toUpperCase(),
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text("Patient : ${data["patientName"]}", style: const TextStyle(color: slate)),
                                Text("Hospital : ${data["hospital"]}", style: const TextStyle(color: slate)),
                                Text("Phone : ${data["phone"]}", style: const TextStyle(color: slate)),
                                Text("Units : ${data["units"]}", style: const TextStyle(color: slate)),
                                const SizedBox(height: 15),
                                Row(
                                  children: [
                                    Expanded(
                                      child: EnchantedButton(
                                        onPressed: () => updateStatus(doc.id, "accepted"),
                                        child: const Text("Accept"),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: EnchantedButton(
                                        onPressed: () => updateStatus(doc.id, "pending"),
                                        child: const Text("Pending"),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: EnchantedButton(
                                        onPressed: () => updateStatus(doc.id, "rejected"),
                                        child: const Text("Reject"),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.delete, color: crimson),
                                    label: const Text("Delete Request", style: TextStyle(color: crimson)),
                                    onPressed: () => deleteRequest(doc.id),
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
          ],
        ),
      ),
    );
  }
}