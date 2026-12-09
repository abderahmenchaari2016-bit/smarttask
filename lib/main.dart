import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const SmartTaskApp());

class SmartTaskApp extends StatelessWidget {
  const SmartTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        cardTheme: const CardThemeData(
          margin: EdgeInsets.symmetric(vertical: 4),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
