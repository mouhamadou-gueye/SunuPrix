import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const SunuPrixApp());
}

class SunuPrixApp extends StatelessWidget {
  const SunuPrixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUNU PRIX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE86A10)),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const LoginScreen(),
    );
  }
}