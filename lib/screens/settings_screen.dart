import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../providers/theme_provider.dart';
import '../services/settings_service.dart';
import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

import 'language_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import 'feedback_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkMode = false;
  bool locationEnabled = true;
  bool locationVisible = false;
  String appVersion = "1.0.0";

  String selectedLanguage = "English";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadAppVersion();
  }

  Future<void> _loadSettings() async {
    notificationsEnabled = await SettingsService.getNotifications();
    darkMode = await SettingsService.getDarkMode();
    locationEnabled = await SettingsService.getLocation();
    selectedLanguage = await SettingsService.getLanguage();
    locationVisible = await SettingsService.getLocationVisibility();

    if (!mounted) return;
    setState(() {
      loading = false;
    });
  }

  Future<void> _loadAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        appVersion = "${packageInfo.version}+${packageInfo.buildNumber}";
      });
    } catch (e) {
      // Fallback to default version if package_info fails
      setState(() {
        appVersion = "1.0.0+1";
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _resetSettings() async {
    await SettingsService.resetSettings();
    await context.read<ThemeProvider>().setDarkMode(false);

    if (!mounted) return;
    setState(() {
      notificationsEnabled = true;
      darkMode = false;
      locationEnabled = true;
      selectedLanguage = "English";
      locationVisible = false;
    });
    _showMessage("Settings reset successfully");
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (loading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Settings"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "Application Settings",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: obsidian,
              ),
            ),

            const SizedBox(height: 20),

            EnchantedCard(
              child: SwitchListTile(
                secondary: const Icon(Icons.notifications_active, color: crimson),
                title: const Text("Push Notifications", style: TextStyle(color: obsidian)),
                subtitle: const Text("Receive emergency blood request alerts", style: TextStyle(color: slate)),
                value: notificationsEnabled,
                onChanged: (value) async {
                  await SettingsService.setNotifications(value);
                  setState(() => notificationsEnabled = value);
                  _showMessage(value ? "Notifications Enabled" : "Notifications Disabled");
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: SwitchListTile(
                secondary: const Icon(Icons.dark_mode, color: Colors.indigo),
                title: const Text("Dark Mode", style: TextStyle(color: obsidian)),
                subtitle: const Text("Enable dark theme", style: TextStyle(color: slate)),
                value: darkMode,
                onChanged: (value) async {
                  await context.read<ThemeProvider>().setDarkMode(value);
                  setState(() => darkMode = value);
                  _showMessage(value ? "Dark Mode Enabled" : "Dark Mode Disabled");
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: SwitchListTile(
                secondary: const Icon(Icons.location_on, color: Colors.green),
                title: const Text("Location Services", style: TextStyle(color: obsidian)),
                subtitle: const Text("Allow nearby donor search", style: TextStyle(color: slate)),
                value: locationEnabled,
                onChanged: (value) async {
                  await SettingsService.setLocation(value);
                  setState(() => locationEnabled = value);
                  _showMessage(value ? "Location Enabled" : "Location Disabled");
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: SwitchListTile(
                secondary: const Icon(Icons.hide_source, color: Colors.blue),
                title: const Text("Share My Location", style: TextStyle(color: obsidian)),
                subtitle: const Text("Show my location to other donors for emergency search", style: TextStyle(color: slate)),
                value: locationVisible,
                onChanged: (value) async {
                  await SettingsService.setLocationVisibility(value);
                  setState(() => locationVisible = value);
                  _showMessage(value ? "Location Shared" : "Location Hidden");
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: ListTile(
                leading: const Icon(Icons.language, color: Colors.blue),
                title: const Text("Language", style: TextStyle(color: obsidian)),
                subtitle: Text(selectedLanguage, style: TextStyle(color: slate)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LanguageScreen()),
                  );
                  selectedLanguage = await SettingsService.getLanguage();
                  if (mounted) setState(() {});
                },
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            EnchantedCard(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: crimson.withOpacity(0.15),
                  child: const Icon(Icons.favorite, color: crimson),
                ),
                title: const Text("About LifeDrop", style: TextStyle(color: obsidian)),
                subtitle: Text("Version $appVersion", style: TextStyle(color: slate)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: "LifeDrop",
                    applicationVersion: appVersion,
                    applicationIcon: CircleAvatar(
                      backgroundColor: crimson.withOpacity(0.15),
                      child: const Icon(Icons.bloodtype, color: crimson),
                    ),
                    applicationLegalese: "© 2026 LifeDrop\nBlood Donation & Emergency Blood Request System",
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: ListTile(
                leading: const Icon(Icons.privacy_tip, color: Colors.green),
                title: const Text("Privacy Policy", style: TextStyle(color: obsidian)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: ListTile(
                leading: const Icon(Icons.description, color: Colors.orange),
                title: const Text("Terms & Conditions", style: TextStyle(color: obsidian)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsConditionsScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: ListTile(
                leading: const Icon(Icons.feedback, color: Colors.purple),
                title: const Text("Send Feedback", style: TextStyle(color: obsidian)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            EnchantedCard(
              child: ListTile(
                leading: const Icon(Icons.restart_alt, color: crimson),
                title: const Text("Reset Settings", style: TextStyle(color: obsidian)),
                subtitle: const Text("Restore default application settings", style: TextStyle(color: slate)),
                trailing: const Icon(Icons.refresh, color: Colors.grey),
                onTap: _resetSettings,
              ),
            ),

            const SizedBox(height: 30),

            Center(
              child: Text(
                "LifeDrop v$appVersion",
                style: TextStyle(
                  color: slate,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}