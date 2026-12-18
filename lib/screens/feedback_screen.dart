import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();

  int rating = 5;
  bool loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance.collection("feedback").add({
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "feedback": _feedbackController.text.trim(),
        "rating": rating,
        "createdAt": FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _emailController.clear();
      _feedbackController.clear();
      setState(() => rating = 5);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Thank you for your feedback!"), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Widget buildStar(int index) {
    return IconButton(
      icon: Icon(
        index <= rating ? Icons.star : Icons.star_border,
        color: gold,
        size: 34,
      ),
      onPressed: () => setState(() => rating = index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Send Feedback"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: crimson.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.feedback, size: 50, color: crimson),
                ),

                const SizedBox(height: 15),

                const Text(
                  "Help us improve LifeDrop",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: obsidian),
                ),

                const SizedBox(height: 25),

                EnchantedCard(
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Full Name",
                      prefixIcon: Icon(Icons.person, color: crimson),
                      border: InputBorder.none,
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? "Enter your name" : null,
                  ),
                ),

                const SizedBox(height: 15),

                EnchantedCard(
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      prefixIcon: Icon(Icons.email, color: crimson),
                      border: InputBorder.none,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return "Enter your email";
                      if (!value.contains("@")) return "Enter a valid email";
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 20),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Rate LifeDrop",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: obsidian),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) => buildStar(index + 1)),
                ),

                const SizedBox(height: 20),

                EnchantedCard(
                  child: TextFormField(
                    controller: _feedbackController,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: "Your Feedback",
                      alignLabelWithHint: true,
                      border: InputBorder.none,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 90),
                        child: Icon(Icons.message, color: crimson),
                      ),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? "Please enter your feedback" : null,
                  ),
                ),

                const SizedBox(height: 30),

                EnchantedButton(
                  onPressed: loading ? null : () => submitFeedback(),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.send), SizedBox(width: 10), Text("Submit Feedback")],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}