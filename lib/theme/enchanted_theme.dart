import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════════════════════════
/// Enchanted LifeDrop Theme
/// ═══════════════════════════════════════════════════════════════════════════
///
/// A magical, blood-donation inspired design system with:
/// - Deep crimson & gold accents
/// - Glassmorphism & gradient effects
/// - Smooth micro-interactions
/// - Dark mode support
/// ═══════════════════════════════════════════════════════════════════════════

// ════════════════════════════════════════════════════════════════════════════
// Colors
// ════════════════════════════════════════════════════════════════════════════

const crimson = Color(0xFFDC143C);      // Deep blood red
const crimsonDark = Color(0xFF8B0000); // Darker crimson
const gold = Color(0xFFFFD700);         // Heroic gold
const goldDark = Color(0xFFB8860B);     // Darker gold
const ivory = Color(0xFFFFFAF0);        // Soft white
const obsidian = Color(0xFF0A0A0A);     // Near black
const slate = Color(0xFF2C3E50);        // Deep slate
const softRed = Color(0xFFFFAAAA);      // Light red tint
const softGold = Color(0xFFFFEAA7);     // Light gold tint
const glassOverlay = Color(0x40FFFFFF); // Semi-transparent white

/// Enchanted color scheme
const EnchantedColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: crimson,
  onPrimary: ivory,
  secondary: gold,
  onSecondary: obsidian,
  surface: ivory,
  onSurface: obsidian,
  error: crimsonDark,
  onError: ivory,
);

const EnchantedDarkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: softRed,
  onPrimary: obsidian,
  secondary: softGold,
  onSecondary: obsidian,
  surface: slate,
  onSurface: ivory,
  error: softRed,
  onError: obsidian,
);

// ════════════════════════════════════════════════════════════════════════════
// Gradients
// ════════════════════════════════════════════════════════════════════════════

/// Primary crimson-to-gold gradient for hero elements
const EnchantedPrimaryGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [crimson, crimsonDark, gold],
);

/// Soft surface gradient for cards
const EnchantedSurfaceGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFFFFF), Color(0xFFF0F0F0)],
);

/// Dark surface gradient
const EnchantedDarkSurfaceGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1A1A1A), Color(0xFF0F0F0F)],
);

/// Glowing edge gradient for borders
final EnchantedGlowGradient = LinearGradient(
  colors: [crimson.withOpacity(0.4), gold.withOpacity(0.4), Colors.transparent],
);

// ════════════════════════════════════════════════════════════════════════════
// Theme Data
// ════════════════════════════════════════════════════════════════════════════

ThemeData get EnchantedLightTheme {
  return ThemeData(
    useMaterial3: true,
    colorScheme: EnchantedColorScheme,
    scaffoldBackgroundColor: const Color(0xFFFDF8F6),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      shadowColor: crimson.withOpacity(0.15),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: crimson,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: crimson.withOpacity(0.4),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: crimson,
        side: const BorderSide(color: crimson, width: 2),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: crimson.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: crimson.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: crimson, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: crimsonDark, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      labelStyle: const TextStyle(
        color: slate,
        fontWeight: FontWeight.w500,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: crimson),
      titleTextStyle: TextStyle(
        color: crimson,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w900,
        color: obsidian,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: obsidian,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: slate,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: slate,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: slate,
        height: 1.6,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: crimson,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFEEEEEE),
      thickness: 1,
    ),
  );
}

ThemeData get EnchantedDarkTheme {
  return ThemeData(
    useMaterial3: true,
    colorScheme: EnchantedDarkColorScheme,
    scaffoldBackgroundColor: const Color(0xFF050505),
    cardTheme: CardThemeData(
      color: Color(0xFF0F0F0F),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      shadowColor: crimson.withOpacity(0.2),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: softRed,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: softRed.withOpacity(0.5),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: softRed,
        side: const BorderSide(color: softRed, width: 2),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF1A1A1A).withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: softRed.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: softRed.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: softRed, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: softRed, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      labelStyle: const TextStyle(
        color: softRed,
        fontWeight: FontWeight.w500,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: softRed),
      titleTextStyle: TextStyle(
        color: softRed,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w900,
        color: ivory,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: ivory,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: ivory,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Color(0xFFCCCCCC),
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Color(0xFFAAAAAA),
        height: 1.6,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: softRed,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF2A2A2A),
      thickness: 1,
    ),
  );
}