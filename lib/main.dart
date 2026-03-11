import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const EcgSuasApp());
}

class EcgSuasApp extends StatelessWidget {
  const EcgSuasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ECG SUAS Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F19), // Deep dark blue/black
        primaryColor: const Color(0xFF00FFCC), // Neon green/cyan
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00FFCC),
          secondary: Color(0xFF00E676),
          error: Color(0xFFFF3D00), // Amber/Red for alerts
          surface: Color(0xFF151C2C), // Slightly lighter for cards
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
          // Keeping some text standard but headings stylized
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF151C2C),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0x3300FFCC), width: 1),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
