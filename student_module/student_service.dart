import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/student_module/student_model.dart';
import 'package:flutter_application_1/student_module/auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StudentService {
  // PUT update only name by studentId
  static Future<Datum> updateName(int studentId, String newName) async {
    final String url = "$baseUrl/$studentId";
    try {
      http.Response response = await http.put(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": newName}),
      );
      if (response.statusCode == 200) {
        return Datum.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('error updating student name: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update student name: ${e.toString()}');
    }
  }

  static const String baseUrl = "http://localhost:8000/api/students";

  // GET (paginated)
  static Future<Student> read({int page = 1}) async {
    final String url = "$baseUrl?page=$page";
    try {
      final headers = await AuthService.authHeaders();
      http.Response response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        return compute(studentFromJson, response.body);
      } else {
        throw Exception('error fetching students: \\${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch students: \\${e.toString()}');
    }
  }

  // GET single student

  static Future<Datum> getById(int id) async {
    final String url = "$baseUrl/$id";
    try {
      final headers = await AuthService.authHeaders();
      http.Response response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        return Datum.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('error fetching student: \\${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch student: \\${e.toString()}');
    }
  }

  // POST create student
  static Future<Datum> create(Datum student) async {
    final String url = baseUrl;
    try {
      final headers = await AuthService.authHeaders();
      http.Response response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(student.toJson()),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Datum.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('error creating student: \\${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create student: \\${e.toString()}');
    }
  }

  // PUT update student
  static Future<Datum> update(int id, Datum student) async {
    final String url = "$baseUrl/$id";
    try {
      final headers = await AuthService.authHeaders();
      http.Response response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(student.toJson()),
      );
      if (response.statusCode == 200) {
        return Datum.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('error updating student: \\${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update student: \\${e.toString()}');
    }
  }

  // DELETE student
  static Future<void> delete(int id) async {
    final String url = "$baseUrl/$id";
    try {
      final headers = await AuthService.authHeaders();
      http.Response response = await http.delete(Uri.parse(url), headers: headers);
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('error deleting student: \\${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to delete student: \\${e.toString()}');
    }
  }
}
