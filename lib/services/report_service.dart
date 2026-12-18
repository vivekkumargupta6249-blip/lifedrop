import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportService {
  /// Export Firestore collection to CSV
  static Future<void> exportCollection({
    required String collectionName,
    required String fileName,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query<Map<String, dynamic>> query =
    FirebaseFirestore.instance.collection(collectionName);

    // Apply date filter only if both dates are provided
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

    if (snapshot.docs.isEmpty) {
      throw Exception("No data available to export.");
    }

    final List<List<dynamic>> rows = [];

    // CSV Header
    final headers = snapshot.docs.first.data().keys.toList();
    rows.add(headers);

    // CSV Rows
    for (final doc in snapshot.docs) {
      final data = doc.data();

      rows.add(
        headers.map((key) {
          final value = data[key];

          if (value == null) {
            return "";
          }

          if (value is Timestamp) {
            return value.toDate().toString();
          }

          if (value is GeoPoint) {
            return "${value.latitude}, ${value.longitude}";
          }

          if (value is List) {
            return value.join(", ");
          }

          if (value is Map) {
            return value.toString();
          }

          return value.toString();
        }).toList(),
      );
    }

    final csvData = const ListToCsvConverter().convert(rows);

    final directory = await getTemporaryDirectory();

    final file = File("${directory.path}/$fileName.csv");

    await file.writeAsString(csvData);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: fileName,
      text: "LifeDrop Report",
    );
  }

  /// Users
  static Future<void> exportUsers({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await exportCollection(
      collectionName: "users",
      fileName: "Users_Report",
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Donors
  static Future<void> exportDonors({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await exportCollection(
      collectionName: "users",
      fileName: "Donors_Report",
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Blood Requests
  static Future<void> exportBloodRequests({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await exportCollection(
      collectionName: "blood_requests",
      fileName: "Blood_Requests_Report",
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Appointments
  static Future<void> exportAppointments({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await exportCollection(
      collectionName: "appointments",
      fileName: "Appointments_Report",
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Blood Inventory
  static Future<void> exportInventory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await exportCollection(
      collectionName: "blood_inventory",
      fileName: "Blood_Inventory_Report",
      startDate: startDate,
      endDate: endDate,
    );
  }
}