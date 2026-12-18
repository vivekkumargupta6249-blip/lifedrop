import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import '../services/settings_service.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selectedLanguage = "English";

  final List<String> languages = [
    "English",
    "Hindi",
    "French",
    "Spanish",
    "German",
    "Arabic",
    "Chinese",
  ];

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    selectedLanguage = await SettingsService.getLanguage();
    if (mounted) setState(() {});
  }

  Future<void> saveLanguage(String language) async {
    await SettingsService.setLanguage(language);

    if (!mounted) return;
    setState(() => selectedLanguage = language);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Language changed to $language"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget languageTile(String language) {
    return EnchantedCard(
      child: RadioListTile<String>(
        value: language,
        groupValue: selectedLanguage,
        title: Text(language, style: const TextStyle(color: obsidian)),
        secondary: const Icon(Icons.language, color: crimson),
        onChanged: (value) {
          if (value != null) saveLanguage(value);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Language"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              const Text(
                "Choose Application Language",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: obsidian),
              ),
              const SizedBox(height: 20),

              ...languages.map(languageTile),

              const SizedBox(height: 20),

              EnchantedCard(
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "Note:\n\n"
                        "Currently only the language preference is saved.\n\n"
                        "Full multilingual translation can be added later using Flutter localization (l10n).",
                    style: TextStyle(fontSize: 15, color: slate),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}