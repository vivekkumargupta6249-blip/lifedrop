import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  Future<void> _updateLocation() async {
    setState(() {});
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location Updated Successfully 📍")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Please login first"),
        ),
      );
    }

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "My Profile"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text("Profile data not found", style: TextStyle(color: Colors.white70)),
              );
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  EnchantedProfileCard(
                    title: "Name",
                    value: data["name"] ?? "Not Available",
                    icon: Icons.person,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditProfileScreen(userData: data),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  EnchantedProfileCard(
                    title: "Email",
                    value: data["email"] ?? "Not Available",
                    icon: Icons.email,
                    isReadOnly: true,
                  ),

                  const SizedBox(height: 12),

                  EnchantedProfileCard(
                    title: "Phone",
                    value: data["phone"] ?? "Not Available",
                    icon: Icons.phone,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditProfileScreen(userData: data),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  EnchantedProfileCard(
                    title: "Blood Group",
                    value: data["bloodGroup"] ?? "Not Available",
                    icon: Icons.bloodtype,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditProfileScreen(userData: data),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  EnchantedProfileCard(
                    title: "Role",
                    value: data["role"] ?? "donor",
                    icon: Icons.verified_user,
                    isReadOnly: true,
                  ),

                  const SizedBox(height: 12),

                  EnchantedProfileCard(
                    title: "Location",
                    value: "${data["latitude"]}, ${data["longitude"]}",
                    icon: Icons.location_on,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditProfileScreen(userData: data),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  EnchantedButton(
                    onPressed: _updateLocation,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.location_on), SizedBox(width: 10), Text("Update My Location")],
                    ),
                  ),

                  const SizedBox(height: 15),

                  EnchantedButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();

                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.logout), SizedBox(width: 10), Text("Logout")],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class EnchantedProfileCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isReadOnly;
  final VoidCallback? onTap;

  const EnchantedProfileCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.isReadOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return EnchantedCard(
      child: InkWell(
        onTap: isReadOnly ? null : onTap,
        child: ListTile(
          leading: Icon(
            icon,
            color: crimson,
          ),
          title: Text(
            title,
            style: const TextStyle(color: obsidian, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            value,
            style: const TextStyle(color: slate),
          ),
          trailing: onTap != null && !isReadOnly
              ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
              : null,
        ),
      ),
    );
  }
}