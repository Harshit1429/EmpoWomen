import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:empower/app/bindings.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/data/services/notification_service.dart';
import 'package:empower/presentation/screens/splash/splash_screen.dart';

/// Firebase config is intentionally NOT hardcoded here. Run
/// `flutterfire configure` in the project root to generate
/// `lib/firebase_options.dart` for your own Firebase project, then
/// swap the `Firebase.initializeApp()` call below to
/// `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await Hive.initFlutter();
  await NotificationService().init();

  runApp(const EmpowerApp());
}

class EmpowerApp extends StatelessWidget {
  const EmpowerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EmpoWer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      initialBinding: InitialBinding(),
      home: const SplashScreen(),
    );
  }
}
