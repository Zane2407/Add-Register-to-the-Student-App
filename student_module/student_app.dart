import 'package:flutter/material.dart';
import 'package:flutter_application_1/student_module/student_screen.dart';

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: StudentScreen(),
      themeMode: ThemeMode.dark,
      theme: ThemeData(brightness: Brightness.dark), // Required fallback
      darkTheme: ThemeData(brightness: Brightness.dark),
    );
  }
}
