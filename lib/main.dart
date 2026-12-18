import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// Global navigator key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize Firebase App Check
    await FirebaseAppCheck.instance.activate();

    // NOTE: The Firestore emulator is disabled because you are running on a
    // PHYSICAL device (moto g57). 10.0.2.2 only works on Android emulators.
    // On a physical phone, this line made every Firestore call fail.
    //
    // If you want the emulator back (e.g. testing on an Android emulator),
    // uncomment the block below:
    //
    // if (kDebugMode) {
    //   FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
    //   debugPrint('LifeDrop: Firestore emulator enabled');
    // }

    // Start the application
    runApp(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const LifeDropApp(),
      ),
    );
  } catch (error) {
    debugPrint('Initialization Error: $error');
    // Show error screen if initialization fails
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Initialization Error: $error')),
        ),
      ),
    );
  }
}

class LifeDropApp extends StatelessWidget {
  const LifeDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'LifeDrop',
          themeMode: themeProvider.themeMode,

          // Light theme
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.red,
            brightness: Brightness.light,

            appBarTheme: const AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
            ),

            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),

            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Dark theme
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.red,
            brightness: Brightness.dark,

            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),

            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),

            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Use StreamBuilder to check auth state and route accordingly
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              // Show splash while checking auth state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }

              // If user is logged in, go to HomeScreen
              if (snapshot.hasData && snapshot.data != null) {
                return const HomeScreen();
              }

              // Otherwise show splash, which will navigate to LoginScreen
              return const SplashScreen();
            },
          ),
        );
      },
    );
  }
}
