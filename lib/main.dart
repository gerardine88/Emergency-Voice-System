import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const EmergencyVoiceApp());
}

class EmergencyVoiceApp extends StatelessWidget {
  const EmergencyVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Emergency Voice System',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const HomeScreen(),
    );
  }
}