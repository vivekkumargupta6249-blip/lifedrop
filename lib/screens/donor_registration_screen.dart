import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import '../services/location_service.dart';

class DonorRegistrationScreen extends StatefulWidget {
  const DonorRegistrationScreen({super.key});

  @override
  State<DonorRegistrationScreen> createState() => _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  String bloodGroup = "O+";
  bool available = true;
  bool loading = false;

  final groups = [
    "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"
  ];

  Future<void> saveDonor() async {
    if (nameController.text.isEmpty || phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all details")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final location = await LocationService.getCurrentLocation();

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set({
        "name": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "bloodGroup": bloodGroup,
        "role": "donor",
        "available": available,
        "latitude": location?.latitude,
        "longitude": location?.longitude,
        "updatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Donor Registration Completed ❤️")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Become a Donor"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: crimson.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.volunteer_activism, color: crimson, size: 40),
                ),
                const SizedBox(height: 20),

                EnchantedCard(
                  child: TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Full Name",
                      prefixIcon: Icon(Icons.person, color: crimson),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                EnchantedCard(
                  child: TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Phone Number",
                      prefixIcon: Icon(Icons.phone, color: crimson),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                EnchantedCard(
                  child: DropdownButtonFormField<String>(
                    value: bloodGroup,
                    decoration: const InputDecoration(
                      labelText: "Blood Group",
                      prefixIcon: Icon(Icons.bloodtype, color: crimson),
                      border: InputBorder.none,
                    ),
                    items: groups.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e, style: const TextStyle(color: obsidian)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => bloodGroup = value!);
                    },
                  ),
                ),

                const SizedBox(height: 15),

                EnchantedCard(
                  child: SwitchListTile(
                    title: const Text("Available for Donation", style: TextStyle(color: obsidian)),
                    secondary: const Icon(Icons.toggle_on, color: crimson),
                    value: available,
                    onChanged: (value) {
                      setState(() => available = value);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                EnchantedButton(
                  onPressed: loading ? null : () => saveDonor(),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Register as Donor", style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}