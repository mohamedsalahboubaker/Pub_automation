import 'package:flutter/material.dart';
import 'screens/dropwise_home.dart';

void main() {
  runApp(const DropWiseApp());
}

class DropWiseApp extends StatelessWidget {
  const DropWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DropWise Automation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0072BC), // Bleu DropWise
        scaffoldBackgroundColor: const Color(0xFFF5F7FA), // Gris très clair
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          iconTheme: IconThemeData(color: Color(0xFF0072BC)),
        ),
      ),
      home: const DropWiseHome(),
    );
  }
}