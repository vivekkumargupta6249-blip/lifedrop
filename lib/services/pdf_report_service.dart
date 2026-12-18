import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfReportService {
  static Future<void> generateCollectionReport({
    required String title,
    required String collection,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query<Map<String, dynamic>> query =
    FirebaseFirestore.instance.collection(collection);

    if (startDate != null && endDate != null) {
      query = query
          .where(
        "createdAt",
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      )
          .where(
        "createdAt",
        isLessThan: Timestamp.fromDate(
          endDate.add(const Duration(days: 1)),
        ),
      );
    }

    final snapshot = await query.get();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Center(
              child: pw.Text(
                "LifeDrop",
                style: pw.TextStyle(
                  fontSize: 26,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                title,
                style: const pw.TextStyle(fontSize: 18),
              ),
            ),

            pw.SizedBox(height: 10),

            pw.Text(
              "Generated: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}",
            ),

            if (startDate != null && endDate != null)
              pw.Text(
                "Period: ${DateFormat('dd MMM yyyy').format(startDate)} - ${DateFormat('dd MMM yyyy').format(endDate)}",
              ),

            pw.SizedBox(height: 20),

            pw.TableHelper.fromTextArray(
              headers: snapshot.docs.isEmpty
                  ? ["No Data"]
                  : snapshot.docs.first.data().keys.toList(),

              data: snapshot.docs.isEmpty
                  ? [
                ["No records found"]
              ]
                  : snapshot.docs.map((doc) {
                final data = doc.data();

                return data.values.map((value) {
                  if (value is Timestamp) {
                    return DateFormat(
                      "dd/MM/yyyy",
                    ).format(value.toDate());
                  }

                  return value.toString();
                }).toList();
              }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}