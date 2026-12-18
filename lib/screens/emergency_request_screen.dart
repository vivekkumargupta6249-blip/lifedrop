import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'matched_donors_screen.dart';

class EmergencyRequestScreen extends StatefulWidget {
  const EmergencyRequestScreen({super.key});

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  final patientController = TextEditingController();
  final hospitalController = TextEditingController();
  final phoneController = TextEditingController();
  final unitsController = TextEditingController();

  String bloodGroup = "O+";

  final List<String> groups = [
    "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"
  ];

  bool loading = false;

  Future<void> submitRequest() async {
    if (patientController.text.trim().isEmpty ||
        hospitalController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        unitsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all details")),
      );
      return;
    }

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    try {
      setState(() {
        loading = true;
      });

      await FirebaseFirestore.instance.collection("blood_requests").add({
        "patientName": patientController.text.trim(),
        "hospital": hospitalController.text.trim(),
        "phone": phoneController.text.trim(),
        "bloodGroup": bloodGroup,
        "units": unitsController.text.trim(),
        "status": "pending",
        "userId": user.uid,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request Submitted Successfully ❤️")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MatchedDonorsScreen(bloodGroup: bloodGroup),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Emergency Request"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const EnchantedHero(
                title: "Emergency Request",
                subtitle: "Provide details to match with donors nearby.",
                icon: Icons.emergency,
              ),
              const SizedBox(height: 24),
              EnchantedCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      TextField(
                        controller: patientController,
                        decoration: const InputDecoration(
                          labelText: "Patient Name",
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: hospitalController,
                        decoration: const InputDecoration(
                          labelText: "Hospital Name",
                          prefixIcon: Icon(Icons.local_hospital_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: "Contact Number",
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: bloodGroup,
                        decoration: const InputDecoration(
                          labelText: "Required Blood Group",
                          prefixIcon: Icon(Icons.bloodtype_outlined),
                        ),
                        items: groups.map((group) {
                          return DropdownMenuItem(
                            value: group,
                            child: Text(group),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            bloodGroup = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: unitsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Required Units",
                          prefixIcon: Icon(Icons.numbers),
                        ),
                      ),
                      const SizedBox(height: 32),
                      EnchantedButton(
                        onPressed: loading ? () {} : submitRequest,
                        child: loading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                "FIND DONORS",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                    color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    patientController.dispose();
    hospitalController.dispose();
    phoneController.dispose();
    unitsController.dispose();
    super.dispose();
  }
}
