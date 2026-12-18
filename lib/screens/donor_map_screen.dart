import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import '../services/location_service.dart';

class DonorMapScreen extends StatefulWidget {
  const DonorMapScreen({super.key});

  @override
  State<DonorMapScreen> createState() => _DonorMapScreenState();
}

class _DonorMapScreenState extends State<DonorMapScreen> {
  GoogleMapController? mapController;
  Position? currentPosition;
  final Set<Marker> markers = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadLocation();
  }

  Future<void> loadLocation() async {
    Position? position = await LocationService.getCurrentLocation();

    if (position != null) {
      setState(() {
        currentPosition = position;
      });
      await loadDonors();
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> loadDonors() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("users")
          .where("role", isEqualTo: "donor")
          .where("isLocationVisible", isEqualTo: true)
          .get();

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        double? latitude;
        double? longitude;

        if (data["latitude"] != null && data["longitude"] != null) {
          latitude = double.tryParse(data["latitude"].toString());
          longitude = double.tryParse(data["longitude"].toString());
        }

        if (latitude != null && longitude != null) {
          double distance = Geolocator.distanceBetween(
                currentPosition!.latitude,
                currentPosition!.longitude,
                latitude,
                longitude,
              ) / 1000;

          markers.add(
            Marker(
              markerId: MarkerId(doc.id),
              position: LatLng(latitude, longitude),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed,
              ),
              infoWindow: InfoWindow(
                title: "Donor",
                snippet: "${data["bloodGroup"] ?? ""} | ${distance.toStringAsFixed(1)} km away",
              ),
            ),
          );
        }
      }

      setState(() {});
    } catch (e) {
      debugPrint("Donor Map Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: enchantedAppBar(context: context, title: "Nearby Donors"),
      body: EnchantedGlowDecorations(
        isDark: isDark,
        child: loading || currentPosition == null
            ? const Center(child: CircularProgressIndicator())
            : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    currentPosition!.latitude,
                    currentPosition!.longitude,
                  ),
                  zoom: 14,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                markers: markers,
                onMapCreated: (controller) {
                  mapController = controller;
                  controller.animateCamera(
                    CameraUpdate.newLatLng(
                      LatLng(
                        currentPosition!.latitude,
                        currentPosition!.longitude,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}