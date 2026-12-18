import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Terms & Conditions"),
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
                      Icons.description,
                      size: 70,
                      color: Colors.orange,
                    ),
                  ),

                  SizedBox(height: 20),

                  Center(
                    child: Text(
                      "LifeDrop Terms & Conditions",
                      textAlign: TextAlign.center,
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
                    "Welcome to LifeDrop. By using this application, you agree to comply with these Terms & Conditions.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "1. Eligibility",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Users must provide accurate information while registering. False information may result in suspension or permanent removal of the account.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "2. Blood Donation",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "LifeDrop only connects blood donors and recipients. The application does not guarantee donor availability or medical eligibility.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "3. User Responsibilities",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "• Provide accurate information.\n"
                        "• Respect other users.\n"
                        "• Do not misuse emergency requests.\n"
                        "• Follow all applicable medical guidelines.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "4. Privacy",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Your personal information is handled according to our Privacy Policy and is used only for providing LifeDrop services.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "5. Limitation of Liability",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "LifeDrop is not responsible for any medical outcomes, delays, or disputes between donors and recipients.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "6. Account Suspension",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Administrators may suspend or permanently remove accounts involved in fraudulent activity or misuse of the platform.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Text(
                    "7. Updates",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: obsidian,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "These Terms & Conditions may be updated periodically. Continued use of the application indicates acceptance of any changes.",
                    style: TextStyle(fontSize: 16, color: slate),
                  ),

                  SizedBox(height: 25),

                  Divider(),

                  SizedBox(height: 15),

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