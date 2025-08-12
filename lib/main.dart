import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_adkar/app_shell.dart';
import 'service_locator.dart' as di;
import 'features/adkar/presentation/pages/home_page.dart';
import 'theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  const AdkarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: di.getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeData>(
        builder: (context, theme) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Daily Adkar Tracker',
            theme: theme,
            home: AppShell(),
          );
        },
      ),
    );
  }
}
