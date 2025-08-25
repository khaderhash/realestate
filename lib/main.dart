import 'package:flutter/material.dart';
import 'package:realestate/screens/auth/auth_check_screen.dart';
import 'package:realestate/screens/auth/auth_screen.dart';
import 'package:realestate/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق العقارات',
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: const AuthCheckScreen(),
    );
  }
}
