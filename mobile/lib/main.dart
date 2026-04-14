import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0F7BFF);
    const bg = Color(0xFF071426);
    const card = Color(0xFF0C203D);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LAWS SmartPort',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: Color(0xFF35D17F),
          surface: card,
        ),
        cardTheme: const CardThemeData(
          color: card,
          elevation: 2,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A1B33),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
