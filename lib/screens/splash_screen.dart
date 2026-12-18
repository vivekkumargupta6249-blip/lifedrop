import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../widgets/enchanted_widgets.dart';
import '../theme/enchanted_theme.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Force dark theme for the splash screen for a cinematic look
    return Scaffold(
      body: EnchantedGlowDecorations(
        isDark: true,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: EnchantedPrimaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: crimson.withOpacity(0.5),
                      blurRadius: 32,
                      spreadRadius: 4,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: const Icon(Icons.bloodtype, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 28),
              ShaderMask(
                shaderCallback: (bounds) => EnchantedPrimaryGradient.createShader(bounds),
                child: const Text(
                  "LifeDrop",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Saving Lives Together",
                style: TextStyle(
                  color: ivory,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(
                color: gold,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}