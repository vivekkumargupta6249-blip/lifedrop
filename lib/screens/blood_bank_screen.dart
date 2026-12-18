import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class BloodBankScreen extends StatefulWidget {
  const BloodBankScreen({super.key});

  @override
  State<BloodBankScreen> createState() => _BloodBankScreenState();
}

class _BloodBankScreenState extends State<BloodBankScreen> {
  final searchController = TextEditingController();
  String search = "";

  Future<void> call(String phone) async {
    final Uri uri = Uri(scheme: "tel", path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> map(double lat, double lng) async {
    final Uri uri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Blood Banks"),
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
                    hintText: "Search City",
                    prefixIcon: const Icon(Icons.search, color: crimson),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() => search = value.toLowerCase());
                  },
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("blood_banks")
                    .orderBy("name")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final banks = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (search.isEmpty) return true;
                    return data["city"].toString().toLowerCase().contains(search);
                  }).toList();

                  if (banks.isEmpty) {
                    return const Center(
                      child: Text("No Blood Banks Found", style: TextStyle(fontSize: 18, color: Colors.white70)),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: banks.length,
                    itemBuilder: (context, index) {
                      final data = banks[index].data() as Map<String, dynamic>;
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
                                    CircleAvatar(
                                      backgroundColor: crimson.withOpacity(0.15),
                                      child: const Icon(Icons.local_hospital, color: crimson),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        data["name"],
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: obsidian,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Text("Address : ${data["address"]}", style: const TextStyle(color: slate)),
                                Text("City : ${data["city"]}", style: const TextStyle(color: slate)),
                                Text("Phone : ${data["phone"]}", style: const TextStyle(color: slate)),
                                Text("Email : ${data["email"]}", style: const TextStyle(color: slate)),
                                const SizedBox(height: 15),
                                Row(
                                  children: [
                                    Expanded(
                                      child: EnchantedButton(
                                        onPressed: () => call(data["phone"]),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [Icon(Icons.call), SizedBox(width: 8), Text("Call")],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: EnchantedButton(
                                        onPressed: () => map(data["latitude"], data["longitude"]),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [Icon(Icons.map), SizedBox(width: 8), Text("Map")],
                                        ),
                                      ),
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
          ],
        ),
      ),
    );
  }
}