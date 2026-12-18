import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import 'chat_screen.dart';
import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AcceptedDonorScreen extends StatelessWidget {
  const AcceptedDonorScreen({super.key});

  Future<void> callDonor(String phone) async {
    final Uri uri = Uri(
      scheme: "tel",
      path: phone,
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> whatsappDonor(String phone) async {
    final Uri uri = Uri.parse(
      "https://wa.me/$phone?text=Hello, I need blood donation assistance.",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Accepted Donor"),
      body: EnchantedGlowDecorations(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("blood_requests")
              .where("status", isEqualTo: "accepted")
              .limit(1)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No donor accepted yet",
                  style: TextStyle(fontSize: 18),
                ),
              );
            }

            final data =
                snapshot.data!.docs.first.data() as Map<String, dynamic>;

            final donorName = data["donorName"] ?? "";
            final donorPhone = data["donorPhone"] ?? "";
            final donorId = data["donorId"] ?? "";
            final bloodGroup = data["bloodGroup"] ?? "";

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.transparent,
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Accepted Donor",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),
                  EnchantedCard(
                    child: ListTile(
                      leading: const Icon(Icons.person, color: crimson),
                      title: const Text("Donor Name"),
                      subtitle: Text(donorName),
                    ),
                  ),
                  const SizedBox(height: 15),
                  EnchantedCard(
                    child: ListTile(
                      leading: const Icon(Icons.phone, color: Colors.green),
                      title: const Text("Phone Number"),
                      subtitle: Text(donorPhone),
                    ),
                  ),
                  const SizedBox(height: 15),
                  EnchantedCard(
                    child: ListTile(
                      leading: const Icon(Icons.bloodtype, color: crimson),
                      title: const Text("Blood Group"),
                      subtitle: Text(bloodGroup),
                    ),
                  ),
                  const SizedBox(height: 30),
                  EnchantedButton(
                    onPressed: () => callDonor(donorPhone),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.call), SizedBox(width: 10), Text("Call Donor")],
                    ),
                  ),
                  const SizedBox(height: 15),
                  EnchantedButton(
                    onPressed: () => whatsappDonor(donorPhone),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.chat), SizedBox(width: 10), Text("WhatsApp")],
                    ),
                  ),
                  const SizedBox(height: 15),
                  EnchantedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            receiverId: donorId,
                            receiverName: donorName,
                          ),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.message), SizedBox(width: 10), Text("Chat with Donor")],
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