import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool loading = true;

  bool registrationEnabled = true;
  bool donorRegistrationEnabled = true;
  bool emergencyEnabled = true;
  bool notificationsEnabled = true;
  bool maintenanceMode = false;

  final DocumentReference settingsRef =
  FirebaseFirestore.instance.collection("app_settings").doc("general");

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final doc = await settingsRef.get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;

        registrationEnabled = data["registrationEnabled"] ?? true;
        donorRegistrationEnabled = data["donorRegistrationEnabled"] ?? true;
        emergencyEnabled = data["emergencyEnabled"] ?? true;
        notificationsEnabled = data["notificationsEnabled"] ?? true;
        maintenanceMode = data["maintenanceMode"] ?? false;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      loading = false;
    });
  }

  Future<void> saveSettings() async {
    try {
      await settingsRef.set({
        "registrationEnabled": registrationEnabled,
        "donorRegistrationEnabled": donorRegistrationEnabled,
        "emergencyEnabled": emergencyEnabled,
        "notificationsEnabled": notificationsEnabled,
        "maintenanceMode": maintenanceMode,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.green, content: Text("Settings updated successfully.")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(e.toString())),
      );
    }
  }

  Widget buildSwitch({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color color = Colors.red,
  }) {
    return EnchantedCard(
      child: SwitchListTile(
        secondary: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: obsidian)),
        subtitle: Text(subtitle, style: const TextStyle(color: slate)),
        value: value,
        onChanged: (v) {
          setState(() {
            onChanged(v);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (loading) {
      return Scaffold(
        body: EnchantedGlowDecorations(
          isDark: isDark,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Admin Settings"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "Application Controls",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: obsidian),
            ),
            const SizedBox(height: 20),

            buildSwitch(
              title: "User Registration",
              subtitle: "Allow new users to register",
              icon: Icons.person_add,
              value: registrationEnabled,
              onChanged: (v) => registrationEnabled = v,
            ),

            buildSwitch(
              title: "Donor Registration",
              subtitle: "Allow donor registration",
              icon: Icons.bloodtype,
              color: Colors.red,
              value: donorRegistrationEnabled,
              onChanged: (v) => donorRegistrationEnabled = v,
            ),

            buildSwitch(
              title: "Emergency Requests",
              subtitle: "Allow emergency requests",
              icon: Icons.emergency,
              color: Colors.orange,
              value: emergencyEnabled,
              onChanged: (v) => emergencyEnabled = v,
            ),

            buildSwitch(
              title: "Notifications",
              subtitle: "Enable push notifications",
              icon: Icons.notifications,
              color: Colors.blue,
              value: notificationsEnabled,
              onChanged: (v) => notificationsEnabled = v,
            ),

            buildSwitch(
              title: "Maintenance Mode",
              subtitle: "Temporarily disable the application",
              icon: Icons.build,
              color: Colors.purple,
              value: maintenanceMode,
              onChanged: (v) => maintenanceMode = v,
            ),

            const SizedBox(height: 30),

            EnchantedButton(
              onPressed: saveSettings,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.save), SizedBox(width: 10), Text("Save Settings")],
              ),
            ),
          ],
        ),
      ),
    );
  }
}