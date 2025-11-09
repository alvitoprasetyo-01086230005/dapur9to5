// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // === LOGIN KE REST API ===
  static Future<Map<String, dynamic>?> login(
    String email,
    String password, {
    bool isAdmin = false,
  }) async {
    final url = isAdmin
        ? 'https://api.dapur95.com/admin/login'  // GANTI DENGAN URL ADMIN
        : 'https://api.dapur95.com/employee/login'; // GANTI DENGAN URL EMPLOYEE

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = data['user'];
      final token = data['token'];

      // Simpan ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('userId', user['id'].toString());
      await prefs.setString('userName', user['name'] ?? 'User');
      await prefs.setBool('isAdmin', isAdmin);

      return {
        'userId': user['id'].toString(),
        'userName': user['name'] ?? 'User',
        'isAdmin': isAdmin,
      };
    } else {
      return null;
    }
  }

  // === GET USER ID ===
  static Future<String?> get currentUserId async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  // === GET USER NAME ===
  static Future<String?> get currentUserName async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userName');
  }

  // === CEK APAKAH ADMIN ===
  static Future<bool> get isAdmin async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isAdmin') ?? false;
  }

  // === LOGOUT ===
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}