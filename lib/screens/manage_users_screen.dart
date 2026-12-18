import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String search = "";

  Future<void> deleteUser(String id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete User"),
          content: const Text(
            "Are you sure you want to delete this user?",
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

    if (confirm == true) {
      await FirebaseFirestore.instance.collection("users").doc(id).delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User deleted successfully")),
        );
      }
    }
  }

  Widget buildUserCard(String id, Map<String, dynamic> data) {
    final name = data["name"] ?? "";
    final email = data["email"] ?? "";
    final phone = data["phone"] ?? "";
    final blood = data["bloodGroup"] ?? "";
    final role = data["role"] ?? "user";

    if (search.isNotEmpty &&
        !name.toLowerCase().contains(search.toLowerCase()) &&
        !blood.toLowerCase().contains(search.toLowerCase())) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EnchantedCard(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: crimson.withOpacity(0.15),
            child: const Icon(Icons.person, color: crimson),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: obsidian)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(email, style: const TextStyle(color: slate)),
              Text(phone, style: const TextStyle(color: slate)),
              Text("Blood Group : $blood", style: const TextStyle(color: slate)),
              Text("Role : $role", style: const TextStyle(color: slate)),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: crimson),
            onPressed: () {
              deleteUser(id);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Manage Users"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: EnchantedCard(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search by name or blood group",
                    prefixIcon: const Icon(Icons.search, color: crimson),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() {
                      search = value;
                    });
                  },
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .orderBy("name")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text("No users found", style: TextStyle(fontSize: 18, color: Colors.white70)),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final doc = snapshot.data!.docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return buildUserCard(doc.id, data);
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