import 'package:flutter/material.dart';
import 'view/login_view.dart';
import 'view/dashboard_view.dart';

void main() {
  runApp(const SParkApp());
}

class SParkApp extends StatelessWidget {
  const SParkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'S-PARK (Smart Parking System)',
      debugShowCheckedModeBanner: false,
      
      // Tema Malam Premium (Dark Theme System)
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
        
        // Skema Warna
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),      // Indigo 500
          secondary: Color(0xFF0EA5E9),    // Sky 500
          surface: Color(0xFF1E293B),      // Slate 800
          error: Color(0xFFEF4444),        // Rose 500
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFFF8FAFC),    // Slate 50
        ),

        // Kustomisasi Card
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B), // Slate 800
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color(0xFF334155), // Slate 700
              width: 1,
            ),
          ),
        ),

        // Kustomisasi App Bar
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Color(0xFFF8FAFC)),
          titleTextStyle: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Kustomisasi Input Form
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E293B), // Slate 800
          hintStyle: const TextStyle(color: Color(0xFF64748B)), // Slate 500
          prefixIconColor: const Color(0xFF94A3B8), // Slate 400
          suffixIconColor: const Color(0xFF94A3B8),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444)),
          ),
        ),

        // Kustomisasi Tombol Utama
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1), // Indigo 500
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      
      // Routing Aplikasi
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginView(),
        '/dashboard': (context) => const DashboardView(),
      },
    );
  }
}
