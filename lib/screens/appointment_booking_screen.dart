import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class AppointmentBookingScreen extends StatefulWidget {
  const AppointmentBookingScreen({super.key});

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final hospitalController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  bool loading = false;

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  Future<void> bookAppointment() async {
    if (hospitalController.text.trim().isEmpty ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all details"),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      setState(() {
        loading = true;
      });

      await FirebaseFirestore.instance.collection("appointments").add({
        "userId": user.uid,
        "hospital": hospitalController.text.trim(),
        "date": Timestamp.fromDate(selectedDate!),
        "time": "${selectedTime!.hour}:${selectedTime!.minute}",
        "status": "Pending",
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Appointment booked successfully"),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  @override
  void dispose() {
    hospitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Book Appointment"),
      body: EnchantedGlowDecorations(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              EnchantedCard(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: hospitalController,
                    decoration: InputDecoration(
                      labelText: "Hospital / Blood Bank",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      prefixIcon: const Icon(Icons.local_hospital, color: crimson),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              EnchantedCard(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today, color: crimson),
                  title: Text(
                    selectedDate == null
                        ? "Select Date"
                        : DateFormat("dd MMM yyyy").format(selectedDate!),
                  ),
                  trailing: TextButton(
                    onPressed: pickDate,
                    child: const Text("Choose", style: TextStyle(color: crimson)),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              EnchantedCard(
                child: ListTile(
                  leading: const Icon(Icons.access_time, color: crimson),
                  title: Text(
                    selectedTime == null
                        ? "Select Time"
                        : selectedTime!.format(context),
                  ),
                  trailing: TextButton(
                    onPressed: pickTime,
                    child: const Text("Choose", style: TextStyle(color: crimson)),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              EnchantedButton(
                onPressed: loading ? () {} : bookAppointment,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Book Appointment"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}