// lib/main.dart (replace build method)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'service_locator.dart' as di;
import 'app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('userAdkarsBox');
  await Hive.openBox('dikrLogsBox');
  di.setupLocator();
  runApp(const AdkarApp());
}

class AdkarApp extends StatelessWidget {
  const AdkarApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF00796B),
    );
    return MaterialApp(
      title: 'Daily Adkar',
      theme: base.copyWith(
        textTheme: GoogleFonts.nunitoTextTheme(base.textTheme),
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const AppShell(),
    );
  }
}
