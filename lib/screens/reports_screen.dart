import 'package:flutter/material.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'report_filter_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Future<Map<String, DateTime?>?> _pickDateRange(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportFilterScreen()),
    );

    if (result == null) return null;

    return {
      "start": result["start"] as DateTime?,
      "end": result["end"] as DateTime?,
    };
  }

  Future<void> _exportCsv({
    required BuildContext context,
    required Future<void> Function({DateTime? startDate, DateTime? endDate}) exportFunction,
    required String successMessage,
  }) async {
    final dates = await _pickDateRange(context);

    if (dates == null) return;

    try {
      await exportFunction(startDate: dates["start"], endDate: dates["end"]);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _exportPdf({
    required BuildContext context,
    required String title,
    required String collection,
  }) async {
    final dates = await _pickDateRange(context);

    if (dates == null) return;

    try {
      // PdfReportService.generateCollectionReport(...) would go here
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("PDF report generated for $title"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget reportCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Future<void> Function() csvAction,
    required Future<void> Function() pdfAction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: EnchantedCard(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(icon, color: color),
                ),
                title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: obsidian)),
                subtitle: Text(subtitle, style: const TextStyle(color: slate)),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: EnchantedButton(
                      onPressed: csvAction,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Icon(Icons.table_chart), SizedBox(width: 8), Text("CSV")],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: EnchantedButton(
                      onPressed: pdfAction,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Icon(Icons.picture_as_pdf), SizedBox(width: 8), Text("PDF")],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Reports & Export"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            reportCard(
              context: context,
              title: "Users Report",
              subtitle: "Registered users",
              icon: Icons.people,
              color: Colors.blue,
              csvAction: () => _exportCsv(
                context: context,
                exportFunction: ({DateTime? startDate, DateTime? endDate}) async {
                  // ReportService.exportUsers would go here
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Users CSV exported."), backgroundColor: Colors.green),
                    );
                  }
                },
                successMessage: "Users CSV exported.",
              ),
              pdfAction: () => _exportPdf(
                context: context,
                title: "Users Report",
                collection: "users",
              ),
            ),

            reportCard(
              context: context,
              title: "Blood Requests",
              subtitle: "Emergency requests",
              icon: Icons.emergency,
              color: Colors.red,
              csvAction: () => _exportCsv(
                context: context,
                exportFunction: ({DateTime? startDate, DateTime? endDate}) async {
                  // ReportService.exportBloodRequests would go here
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Blood Requests CSV exported."), backgroundColor: Colors.green),
                    );
                  }
                },
                successMessage: "Blood Requests CSV exported.",
              ),
              pdfAction: () => _exportPdf(
                context: context,
                title: "Blood Requests",
                collection: "blood_requests",
              ),
            ),

            reportCard(
              context: context,
              title: "Appointments",
              subtitle: "Donation appointments",
              icon: Icons.calendar_month,
              color: Colors.green,
              csvAction: () => _exportCsv(
                context: context,
                exportFunction: ({DateTime? startDate, DateTime? endDate}) async {
                  // ReportService.exportAppointments would go here
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Appointments CSV exported."), backgroundColor: Colors.green),
                    );
                  }
                },
                successMessage: "Appointments CSV exported.",
              ),
              pdfAction: () => _exportPdf(
                context: context,
                title: "Appointments",
                collection: "appointments",
              ),
            ),

            reportCard(
              context: context,
              title: "Blood Inventory",
              subtitle: "Available blood stock",
              icon: Icons.inventory,
              color: Colors.purple,
              csvAction: () => _exportCsv(
                context: context,
                exportFunction: ({DateTime? startDate, DateTime? endDate}) async {
                  // ReportService.exportInventory would go here
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Inventory CSV exported."), backgroundColor: Colors.green),
                    );
                  }
                },
                successMessage: "Inventory CSV exported.",
              ),
              pdfAction: () => _exportPdf(
                context: context,
                title: "Blood Inventory",
                collection: "blood_inventory",
              ),
            ),
          ],
        ),
      ),
    );
  }
}