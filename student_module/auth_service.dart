import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _apiBase = "http://localhost:8000/api";
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  static Future<String?> getToken() async {
    return _secureStorage.read(key: 'auth_token');
  }

  static Future<void> clearToken() async {
    await _secureStorage.delete(key: 'auth_token');
  }

  static Future<Map<String, String>> authHeaders({
    Map<String, String>? extra,
  }) async {
    final String? token = await getToken();
    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      ...?extra,
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final Uri url = Uri.parse("$_apiBase/login");
    final http.Response response = await http.post(
      url,
      headers: <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      // Try common token field names
      final String? token =
          (body['token'] ?? body['access_token'] ?? body['data']?['token'])
              ?.toString();
      if (token == null || token.isEmpty) {
        throw Exception('Login succeeded but token missing in response');
      }
      await saveToken(token);
    } else {
      String message = 'Login failed: HTTP ${response.statusCode}';
      try {
        final Map<String, dynamic> body =
            jsonDecode(response.body) as Map<String, dynamic>;
        message = body['message']?.toString() ?? message;
      } catch (_) {}
      throw Exception(message);
    }
  }

  static Future<void> logout() async {
    final Uri url = Uri.parse("$_apiBase/logout");
    final Map<String, String> headers = await authHeaders();
    final http.Response response = await http.post(url, headers: headers);
    // Regardless of server response, clear token locally
    await clearToken();
    if (response.statusCode != 200 && response.statusCode != 204) {
      // Not fatal to UI flow; server might already consider us logged out
      return;
    }
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final Uri url = Uri.parse("$_apiBase/register");
    final http.Response response = await http.post(
      url,
      headers: const <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      final String? token =
          (body['token'] ?? body['access_token'] ?? body['data']?['token'])
              ?.toString();
      if (token != null && token.isNotEmpty) {
        await saveToken(token);
      }
      return;
    } else {
      String message = 'Register failed: HTTP ${response.statusCode}';
      try {
        final Map<String, dynamic> body =
            jsonDecode(response.body) as Map<String, dynamic>;
        message = body['message']?.toString() ?? message;
      } catch (_) {}
      throw Exception(message);
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final Uri url = Uri.parse("$_apiBase/profile");
    final Map<String, String> headers = await authHeaders();
    final http.Response response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      // Expected shape: { success, data: { user: {...} } }
      final dynamic user = body['data']?['user'];
      if (user is Map<String, dynamic>) return user;
      return body;
    }
    throw Exception('Failed to fetch profile: HTTP ${response.statusCode}');
  }

  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final Uri url = Uri.parse("$_apiBase/change-password");
    final Map<String, String> headers = await authHeaders();
    final http.Response response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(<String, String>{
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      }),
    );
    if (response.statusCode == 200) {
      // Server revokes tokens; ensure local token cleared
      await clearToken();
      return;
    }
    String message = 'Change password failed: HTTP ${response.statusCode}';
    try {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      message = body['message']?.toString() ?? message;
    } catch (_) {}
    throw Exception(message);
  }

  static Future<void> forgotPassword({required String email}) async {
    final Uri url = Uri.parse("$_apiBase/forgot-password");
    final http.Response response = await http.post(
      url,
      headers: const <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{'email': email}),
    );
    if (response.statusCode == 200) return;
    String message = 'Request failed: HTTP ${response.statusCode}';
    try {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      message = body['message']?.toString() ?? message;
    } catch (_) {}
    throw Exception(message);
  }
}
