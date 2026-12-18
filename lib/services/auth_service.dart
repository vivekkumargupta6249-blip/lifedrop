import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'rate_limit_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ==========================
  // Register User
  // ==========================
  Future<UserCredential> registerUser(
      String email,
      String password,
      String name,
      String phone,
      String bloodGroup,
      ) async {
    try {
      final UserCredential credential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      Position? position;

      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();

          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          if (permission != LocationPermission.denied &&
              permission != LocationPermission.deniedForever) {
            position = await Geolocator.getCurrentPosition();
          }
        }
      } catch (_) {}

      await _firestore.collection("users").doc(credential.user!.uid).set({
        "uid": credential.user!.uid,
        "name": name,
        "email": email,
        "phone": phone,
        "bloodGroup": bloodGroup,
        "role": "donor",
        "latitude": position?.latitude,
        "longitude": position?.longitude,
        "isAvailable": true,
        "isLocationVisible": false, // Donors must explicitly opt in to share location
        "createdAt": FieldValue.serverTimestamp(),
      });

      return credential;
    } on FirebaseAuthException catch (_) {
      throw Exception("Authentication failed. Please try again.");
    }
  }

// ==========================
  // Update User Profile
  // ==========================
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? bloodGroup,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not authenticated");
    }

    try {
      final updates = <String, dynamic>{};

      if (name != null && name.trim().isNotEmpty) {
        updates["name"] = name.trim();
      }

      if (phone != null && phone.trim().isNotEmpty) {
        updates["phone"] = phone.trim();
      }

      if (bloodGroup != null && bloodGroup.trim().isNotEmpty) {
        updates["bloodGroup"] = bloodGroup.trim();
      }

      if (updates.isEmpty) return;

      await _firestore.collection("users").doc(user.uid).update(updates);
    } on FirebaseAuthException catch (_) {
      throw Exception("Profile update failed. Please try again.");
    }
  }

  // ==========================
  // Login User (Email/Password)
  // ==========================
  Future<UserCredential> loginUser(
      String email,
      String password,
      ) async {
    // Check rate limit, but fail-open: if the backend (Cloud Functions)
    // is unreachable or not deployed, we allow the login attempt anyway.
    try {
      final rateLimitService = RateLimitService.withDefaults();

      final rateLimitResult =
      await rateLimitService.checkLoginAttempt(email: email);

      if (!rateLimitResult['allowed']) {
        throw Exception(rateLimitResult['message'] ?? 'Rate limit exceeded');
      }
    } on Exception catch (e) {
      // Re-throw genuine rate-limit rejections (they carry the message).
      final msg = e.toString();
      if (msg.contains('Rate limit') || msg.contains('too many') || msg.contains('Try again')) {
        rethrow;
      }
      // Otherwise it's an infrastructure error — log and continue.
      print("Rate limit check skipped: $e");
    } catch (e) {
      print("Rate limit check skipped: $e");
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Location update is non-critical — never block login on it.
    try {
      await updateCurrentLocation();
    } catch (e) {
      print("Location update skipped: $e");
    }

    return credential;
  }

  // ==========================
  // Google Sign-In
  // ==========================
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
      await _auth.signInWithCredential(credential);

      final User? user = userCredential.user;

      if (user != null) {
        final docRef = _firestore.collection("users").doc(user.uid);
        final docSnapshot = await docRef.get();

        // If it's a new user, create their document in Firestore
        if (!docSnapshot.exists) {
          await docRef.set({
            "uid": user.uid,
            "name": user.displayName ?? "User",
            "email": user.email ?? "",
            "phone": user.phoneNumber ?? "",
            "bloodGroup": "", // To be filled later in profile
            "role": "donor",
            "isAvailable": true,
            "isLocationVisible": false, // Donors must explicitly opt in to share location
            "createdAt": FieldValue.serverTimestamp(),
          });
        }

        // Update current location for the user
        await updateCurrentLocation();
      }

      return userCredential;
    } on FirebaseAuthException catch (_) {
      throw Exception("Sign-in failed. Please try again.");
    } catch (_) {
      throw Exception("Sign-in failed. Please try again.");
    }
  }

  // ==========================
  // Logout
  // ==========================
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ==========================
  // Current User
  // ==========================
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ==========================
  // Update Donor Location
  // ==========================
  Future<void> updateCurrentLocation() async {
    final user = _auth.currentUser;

    if (user == null) return;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await _firestore.collection("users").doc(user.uid).update({
        "latitude": position.latitude,
        "longitude": position.longitude,
        "lastLocationUpdate": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Location update failed: $e");
    }
  }

  // ==========================
  // Forgot Password
  // ==========================
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email,
      );
    } on FirebaseAuthException catch (_) {
      throw Exception("Password reset failed. Please try again.");
    }
  }
}