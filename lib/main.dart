import 'package:flutter/material.dart';
import 'package:smart_career_builder/startup_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Career Builder',
      theme: ThemeData(
        primaryColor: const Color(0xFFF8F8FF),
        scaffoldBackgroundColor: const Color(0xFFF8F8FF),
      ),
      home: const StartupScreen(),
    );
  }
}
