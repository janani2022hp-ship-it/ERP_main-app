// main.dart

import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_screen.dart';
import 'services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PushNotificationService.initialize();
  runApp(const PinesphereErpApp());
}

class PinesphereErpApp extends StatelessWidget {
  const PinesphereErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pinesphere ERP',
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
