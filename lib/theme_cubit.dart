import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

/// A simple Cubit for managing application themes.
///
/// We expose a list of available themes so new color schemes can be added
/// easily. The current theme is stored and can be updated. In the future,
/// this cubit could persist the selected theme to Hive or shared preferences.
class ThemeCubit extends Cubit<ThemeData> {
  ThemeCubit() : super(_calmTheme);

  /// Default calm theme (soft teal, gold accents).
  static final ThemeData _calmTheme = ThemeData(
    useMaterial3: true,
    primaryColor: const Color(0xFF00796B),
    scaffoldBackgroundColor: const Color(0xFFF5F7F6),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF00796B),
      secondary: Color(0xFFD4AF37),
      background: Color(0xFFF5F7F6),
      onPrimary: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Color(0xFF00796B),
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    textTheme: GoogleFonts.nunitoTextTheme(ThemeData.light().textTheme).copyWith(
      bodyLarge: GoogleFonts.nunito(color: Colors.black87, fontSize: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
  );

  /// A playful gaming theme with darker background and vibrant accent colors.
  static final ThemeData _gamingTheme = ThemeData(
    useMaterial3: true,
    primaryColor: const Color(0xFF4A148C),
    scaffoldBackgroundColor: const Color(0xFF1B1E23),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4A148C),
      secondary: Color(0xFF00BFA6),
      background: Color(0xFF1B1E23),
      onPrimary: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Color(0xFF4A148C),
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme).copyWith(
      bodyLarge: GoogleFonts.nunito(color: Colors.white, fontSize: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00BFA6),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF2C2E33),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade700),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00BFA6), width: 2),
      ),
    ),
  );

  /// Switch to the next theme in the list. Currently toggles between calm and
  /// gaming themes. Additional themes can be added to [_themes].
  void toggleTheme() {
    final current = state;
    if (current == _calmTheme) {
      emit(_gamingTheme);
    } else {
      emit(_calmTheme);
    }
  }
}