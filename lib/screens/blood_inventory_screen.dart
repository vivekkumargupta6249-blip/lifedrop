import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class BloodInventoryScreen extends StatefulWidget {
  const BloodInventoryScreen({super.key});

  @override
  State<BloodInventoryScreen> createState() => _BloodInventoryScreenState();
}

class _BloodInventoryScreenState extends State<BloodInventoryScreen> {
  final TextEditingController searchController = TextEditingController();
  String search = "";

  final List<String> bloodGroups = [
    "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"
  ];

  Future<void> addInventory() async {
    String bloodGroup = bloodGroups.first;
    final unitsController = TextEditingController();
    final hospitalController = TextEditingController();
    final cityController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Blood Stock"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EnchantedCard(
                  child: DropdownButtonFormField<String>(
                    value: bloodGroup,
                    decoration: const InputDecoration(
                      labelText: "Blood Group",
                      border: InputBorder.none,
                    ),
                    items: bloodGroups
                        .map(
                          (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, style: const TextStyle(color: obsidian)),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      bloodGroup = value!;
                    },
                  ),
                ),
                const SizedBox(height: 12),
                EnchantedCard(
                  child: TextField(
                    controller: unitsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Units",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                EnchantedCard(
                  child: TextField(
                    controller: hospitalController,
                    decoration: const InputDecoration(
                      labelText: "Hospital",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                EnchantedCard(
                  child: TextField(
                    controller: cityController,
                    decoration: const InputDecoration(
                      labelText: "City",
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            EnchantedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("blood_inventory")
                    .add({
                  "bloodGroup": bloodGroup,
                  "units": int.tryParse(unitsController.text) ?? 0,
                  "hospital": hospitalController.text.trim(),
                  "city": cityController.text.trim(),
                  "lastUpdated": FieldValue.serverTimestamp(),
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Inventory Added Successfully")),
                  );
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> editInventory(String id, Map<String, dynamic> data) async {
    final unitsController = TextEditingController(text: data["units"].toString());

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Update Units"),
          content: EnchantedCard(
            child: TextField(
              controller: unitsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Units",
                border: InputBorder.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            EnchantedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("blood_inventory")
                    .doc(id)
                    .update({
                  "units": int.tryParse(unitsController.text) ?? 0,
                  "lastUpdated": FieldValue.serverTimestamp(),
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Inventory Updated")),
                  );
                }
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteInventory(String id) async {
    bool confirm = false;

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Delete"),
          content: const Text("Delete this inventory record?"),
          actions: [
            TextButton(
              child: const Text("No"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            EnchantedButton(
              onPressed: () {
                confirm = true;
                Navigator.pop(context);
              },
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );

    if (!confirm) return;

    await FirebaseFirestore.instance
        .collection("blood_inventory")
        .doc(id)
        .delete();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Inventory Deleted")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Blood Inventory"),
      floatingActionButton: FloatingActionButton(
        backgroundColor: crimson,
        onPressed: addInventory,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: EnchantedCard(
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "Search Blood Group",
                    prefixIcon: const Icon(Icons.search, color: crimson),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() => search = value.toUpperCase());
                  },
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("blood_inventory")
                    .orderBy("lastUpdated", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (search.isEmpty) return true;
                    return data["bloodGroup"].toString().toUpperCase().contains(search);
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text("No Blood Stock Found", style: TextStyle(fontSize: 18, color: Colors.white70)),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: docs.length,
                    itemBuilder: (_, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: EnchantedCard(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: crimson.withOpacity(0.15),
                              child: Text(
                                data["bloodGroup"],
                                style: const TextStyle(fontWeight: FontWeight.bold, color: crimson),
                              ),
                            ),
                            title: Text(data["hospital"], style: const TextStyle(color: obsidian)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("City : ${data["city"]}", style: const TextStyle(color: slate)),
                                Text("Units : ${data["units"]}", style: const TextStyle(color: slate)),
                              ],
                            ),
                            trailing: PopupMenuButton(
                              itemBuilder: (_) => [
                                const PopupMenuItem(value: 1, child: Text("Edit")),
                                const PopupMenuItem(value: 2, child: Text("Delete")),
                              ],
                              onSelected: (value) {
                                if (value == 1) {
                                  editInventory(doc.id, data);
                                } else {
                                  deleteInventory(doc.id);
                                }
                              },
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