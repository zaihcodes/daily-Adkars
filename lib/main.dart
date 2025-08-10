import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'service_locator.dart' as di;
import 'features/adkar/presentation/pages/home_page.dart';

/// Entry point of the application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Hive and open required boxes.
  await Hive.initFlutter();
  await Hive.openBox('userAdkarsBox');
  await Hive.openBox('dikrLogsBox');
  // Setup dependency injection.
  di.setupLocator();
  runApp(const AdkarApp());
}

/// Root widget of the app.
class AdkarApp extends StatelessWidget {
  const AdkarApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Adkar Tracker',
      theme: ThemeData(
        // Define a gentle, spiritual palette.
        primaryColor: const Color(0xFF00796B), // deep teal
        scaffoldBackgroundColor: const Color(0xFFF5F7F6), // soft off‑white
        colorScheme: ColorScheme.light(
          primary: const Color(0xFF00796B),
          secondary: const Color(0xFFD4AF37), // subtle gold accent
          background: const Color(0xFFF5F7F6),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Color(0xFF00796B),
          foregroundColor: Colors.white,
        ),
        // Use GoogleFonts Nunito for a modern look that supports Arabic/English.
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          bodyLarge: GoogleFonts.nunito(color: Colors.black87),
          bodyMedium: GoogleFonts.nunito(color: Colors.black87),
          titleLarge: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00796B),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00796B), width: 2),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}