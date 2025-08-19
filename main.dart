import 'package:flutter/material.dart';
import 'package:flutter_application_1/student_module/auth_service.dart';
import 'student_module/student_screen.dart';
import 'student_module/login_screen.dart';
import 'student_module/register_screen.dart';
import 'student_module/profile_screen.dart';
import 'student_module/change_password_screen.dart';
import 'student_module/forgot_password_screen.dart';

void main() {
  runApp(const AppRoot());
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  Future<bool>? _hasTokenFuture;

  @override
  void initState() {
    super.initState();
    _hasTokenFuture = _checkToken();
  }

  Future<bool> _checkToken() async {
    final token = await AuthService.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/students': (context) => const StudentScreen(),
        '/register': (context) => const RegisterScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/change-password': (context) => const ChangePasswordScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
      },
      home: FutureBuilder<bool>(
        future: _hasTokenFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final bool isLoggedIn = snapshot.data == true;
          return isLoggedIn ? const StudentScreen() : const LoginScreen();
        },
      ),
    );
  }
}
