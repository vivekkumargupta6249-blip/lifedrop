import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsService {
  static const String _notificationsKey = "notifications_enabled";
  static const String _darkModeKey = "dark_mode";
  static const String _locationKey = "location_enabled";
  static const String _locationVisibleKey = "location_visible";
  static const String _languageKey = "language";

  // ================= Notifications =================

  static Future<void> setNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
  }

  static Future<bool> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  // ================= Dark Mode =================

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  // ================= Location =================

  static Future<void> setLocation(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_locationKey, value);
  }

  static Future<bool> getLocation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_locationKey) ?? true;
  }

  // ================= Language =================

  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? "English";
  }

  // ================= Location Visibility =================

  static Future<void> setLocationVisibility(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_locationVisibleKey, value);

    // Also update Firestore to keep it synced
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
        "isLocationVisible": value,
      });
    }
  }

  static Future<bool> getLocationVisibility() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_locationVisibleKey) ?? false;
  }

  // ================= Reset =================

  static Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_notificationsKey);
    await prefs.remove(_darkModeKey);
    await prefs.remove(_locationKey);
    await prefs.remove(_languageKey);
    await prefs.remove(_locationVisibleKey);
  }
}