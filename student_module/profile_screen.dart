import 'package:flutter/material.dart';
import 'package:flutter_application_1/student_module/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _futureProfile;

  @override
  void initState() {
    super.initState();
    _futureProfile = AuthService.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureProfile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final Map<String, dynamic>? user = snapshot.data;
          if (user == null) return const SizedBox();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('Name'),
                subtitle: Text(user['name']?.toString() ?? '-'),
              ),
              ListTile(
                title: const Text('Email'),
                subtitle: Text(user['email']?.toString() ?? '-'),
              ),
              ListTile(
                title: const Text('Created at'),
                subtitle: Text(user['created_at']?.toString() ?? '-'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed:
                    () => Navigator.of(context).pushNamed('/change-password'),
                child: const Text('Change Password'),
              ),
            ],
          );
        },
      ),
    );
  }
}
