import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';
import 'package:empower/presentation/screens/auth/login_screen.dart';
import 'package:empower/presentation/screens/home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), _redirect);
  }

  void _redirect() {
    final authController = Get.find<AuthController>();
    if (authController.isLoggedIn) {
      Get.offAll(() => const HomeScreen());
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shield, color: Colors.white, size: 90),
            const SizedBox(height: 20),
            const Text('EmpoWer', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Your safety, always with you', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
