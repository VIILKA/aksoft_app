import 'package:aksoft_app/core/theme/app_theme.dart';
import 'package:aksoft_app/di/injection.dart';
import 'package:aksoft_app/presentation/appointments/list/appointment_list_screen.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Appointment Manager',
      theme: AppTheme.lightTheme,
      home: const AppointmentListScreen(),
    );
  }
}
