import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'location_service.dart';
class DonorLocationService {
  static Future updateDonorLocation() async {
    User? user =
        FirebaseAuth.instance.currentUser;
    if(user==null){
      return;
    }
    var position =
    await LocationService.getCurrentLocation();
    if(position==null){
      return;
    }
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .update({
      "latitude":
      position.latitude,
      "longitude":
      position.longitude,
      "locationUpdated":
      FieldValue.serverTimestamp(),
    });
  }
}