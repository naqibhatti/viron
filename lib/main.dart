import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const VironApp());
}

class VironApp extends StatelessWidget {
  const VironApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viron',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
