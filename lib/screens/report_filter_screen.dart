import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';

class ReportFilterScreen extends StatefulWidget {
  const ReportFilterScreen({super.key});

  @override
  State<ReportFilterScreen> createState() => _ReportFilterScreenState();
}

class _ReportFilterScreenState extends State<ReportFilterScreen> {
  DateTime? startDate;
  DateTime? endDate;

  Future<void> pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => startDate = date);
    }
  }

  Future<void> pickEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => endDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Report Filter"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              EnchantedCard(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today, color: crimson),
                  title: const Text("Start Date", style: TextStyle(color: obsidian)),
                  subtitle: Text(
                    startDate == null
                        ? "Select date"
                        : DateFormat("dd MMM yyyy").format(startDate!),
                    style: const TextStyle(color: slate),
                  ),
                  onTap: pickStartDate,
                ),
              ),

              const SizedBox(height: 20),

              EnchantedCard(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month, color: crimson),
                  title: const Text("End Date", style: TextStyle(color: obsidian)),
                  subtitle: Text(
                    endDate == null
                        ? "Select date"
                        : DateFormat("dd MMM yyyy").format(endDate!),
                    style: const TextStyle(color: slate),
                  ),
                  onTap: pickEndDate,
                ),
              ),

              const Spacer(),

              EnchantedButton(
                onPressed: () {
                  if (startDate == null || endDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Select both dates")),
                    );
                    return;
                  }
                  Navigator.pop(context, {"start": startDate, "end": endDate});
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Icon(Icons.download), SizedBox(width: 10), Text("Generate Report")],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}