import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Privacy Policy"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: EnchantedCard(
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Icon(
                      Icons.privacy_tip,
                      size: 70,
                      color: crimson,
                    ),
                  ),

                  SizedBox(height: 20),

                  Center(
                    child: Text(
                      "LifeDrop Privacy Policy",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: obsidian,
                      ),
                    ),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "Effective Date: July 2026",
                    style: TextStyle(fontWeight: FontWeight.bold, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "LifeDrop respects your privacy and is committed to protecting your personal information.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Information We Collect",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "• Full Name\n"
                        "• Email Address\n"
                        "• Phone Number\n"
                        "• Blood Group\n"
                        "• Location\n"
                        "• Profile Information",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "How We Use Your Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "• Find nearby donors\n"
                        "• Process emergency blood requests\n"
                        "• Improve application performance\n"
                        "• Send important notifications",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Data Security",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Your data is securely stored using Firebase services. We take reasonable measures to protect your information against unauthorized access.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Sharing of Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "LifeDrop does not sell or rent your personal information. Information is only shared when necessary to connect donors and recipients.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Your Rights",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "You may update or delete your account information at any time by contacting the application administrator.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 20),

                  Divider(),

                  SizedBox(height: 10),

                  Center(
                    child: Text(
                      "© 2026 LifeDrop\nAll Rights Reserved",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: slate),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}