import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'services/ml_service.dart';
import 'utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Start loading ML model in background (don't wait)
  MLService().loadModel().then((_) {
    AppLogger.info('ML model loaded in background');
  }).catchError((e) {
    AppLogger.error('Error loading ML model', e);
  });
  
  runApp(const PlantGuardApp());
}

class PlantGuardApp extends StatelessWidget {
  const PlantGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

